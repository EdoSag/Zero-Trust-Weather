import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_weather/app/providers.dart';
import 'package:zerotrust_weather/weather/models.dart';
import 'package:zerotrust_weather/weather/units.dart';
import 'package:zerotrust_weather/weather/weather_source.dart';

import '../support/app.dart';

/// The app as it would start on [prefs], without a screen.
ProviderContainer start(FakeSource source, PreferencesStore prefs) {
  final container = ProviderContainer(
    overrides: weatherOverrides(source, source.clock, prefs),
  );
  addTearDown(container.dispose);
  // As the home screen does: it keeps watching.
  container.listen(weatherProvider, (_, _) {});
  return container;
}

/// Lets everything under way finish.
Future<AsyncValue<WeatherView?>> settled(ProviderContainer container) async {
  for (var i = 0; i < 50; i++) {
    await Future<void>.delayed(Duration.zero);
    if (!container.read(weatherProvider).isLoading) break;
  }
  return container.read(weatherProvider);
}

const unreachable = WeatherFailure(WeatherFailureKind.unreachable);

void main() {
  group('when the source is asked', () {
    test('with no place picked, never', () async {
      final source = FakeSource(Clock());
      final container = start(source, InMemoryPreferencesStore());
      final weather = await settled(container);
      expect(weather.hasValue, isTrue);
      expect(weather.value, isNull);
      expect(source.asked, isEmpty);
      expect(source.searches, isEmpty);
    });

    test('once on opening, for the place on screen', () async {
      final source = FakeSource(Clock());
      final container = start(source, storeWith([telAviv, tiberias]));
      final weather = await settled(container);
      expect(source.asked, [telAviv]);
      expect(weather.value!.place, telAviv);
      expect(weather.value!.forecast.current.temperature, 18.4);
      expect(weather.value!.failure, isNull);
    });

    test('opening again within half an hour asks nothing', () async {
      final clock = Clock();
      final source = FakeSource(clock);
      final prefs = storeWith([telAviv]);
      await settled(start(source, prefs));
      expect(source.asked, hasLength(1));

      clock.pass(const Duration(minutes: 29));
      final again = await settled(start(source, prefs));
      expect(source.asked, hasLength(1));
      expect(again.value!.forecast.fetchedAt, noon);

      clock.pass(const Duration(minutes: 2));
      final later = await settled(start(source, prefs));
      expect(source.asked, hasLength(2));
      expect(later.value!.forecast.fetchedAt, clock.now);
    });

    test('coming back to the app asks only once the forecast is old', () async {
      final clock = Clock();
      final source = FakeSource(clock);
      final container = start(source, storeWith([telAviv]));
      await settled(container);
      final weather = container.read(weatherProvider.notifier);

      clock.pass(const Duration(minutes: 10));
      await weather.refreshIfStale();
      expect(source.asked, hasLength(1));

      clock.pass(const Duration(minutes: 25));
      await weather.refreshIfStale();
      expect(source.asked, hasLength(2));
      expect(
        container.read(weatherProvider).value!.forecast.fetchedAt,
        clock.now,
      );
    });

    test('a refresh asks whatever the age', () async {
      final source = FakeSource(Clock());
      final container = start(source, storeWith([telAviv]));
      await settled(container);
      source.temperature = 21;
      await container.read(weatherProvider.notifier).refresh();
      expect(source.asked, hasLength(2));
      expect(
        container.read(weatherProvider).value!.forecast.current.temperature,
        21,
      );
    });

    test('a failed request is not repeated by itself', () async {
      final source = FakeSource(Clock())..failure = unreachable;
      final container = start(source, storeWith([telAviv]));
      final weather = await settled(container);
      expect(weather.hasError, isTrue);
      expect(weather.error, unreachable);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      expect(source.asked, hasLength(1));

      // Asked again by the user, with the connection back.
      source.failure = null;
      await container.read(weatherProvider.notifier).refresh();
      expect((await settled(container)).value!.place, telAviv);
      expect(source.asked, hasLength(2));
    });

    test('picking another place asks for that one', () async {
      final source = FakeSource(Clock());
      final container = start(source, storeWith([telAviv, tiberias]));
      await settled(container);
      await container.read(placesProvider.notifier).select(tiberias.id);
      final weather = await settled(container);
      expect(source.asked, [telAviv, tiberias]);
      expect(weather.value!.place, tiberias);

      // Back to the first within half an hour: its kept forecast serves.
      await container.read(placesProvider.notifier).select(telAviv.id);
      expect((await settled(container)).value!.place, telAviv);
      expect(source.asked, [telAviv, tiberias]);
    });
  });

  group('without a connection', () {
    test('the kept forecast is shown, marked as kept', () async {
      final clock = Clock();
      final old = forecastAt(noon.subtract(const Duration(hours: 3)));
      final source = FakeSource(clock)..failure = unreachable;
      final container = start(
        source,
        storeWith([telAviv], kept: {telAviv: old}),
      );
      final weather = await settled(container);
      expect(source.asked, hasLength(1));
      expect(weather.value!.failure, unreachable);
      expect(weather.value!.forecast.fetchedAt, old.fetchedAt);
    });

    test('a refresh that fails keeps what was on screen', () async {
      final source = FakeSource(Clock());
      final container = start(source, storeWith([telAviv]));
      await settled(container);
      source.failure = const WeatherFailure(WeatherFailureKind.busy);
      await container.read(weatherProvider.notifier).refresh();
      final weather = container.read(weatherProvider);
      expect(weather.value!.forecast.current.temperature, 18.4);
      expect(weather.value!.failure!.kind, WeatherFailureKind.busy);
    });

    test('a kept forecast nobody can read counts as none', () async {
      final prefs = storeWith([telAviv]);
      prefs.values[ForecastCache.keyOf(telAviv.id)] = '{"v":1,"at":"soon"';
      final source = FakeSource(Clock());
      final weather = await settled(start(source, prefs));
      expect(source.asked, hasLength(1));
      expect(weather.value!.failure, isNull);
    });
  });

  group('the list of places', () {
    test('a new place goes on the list and on screen', () async {
      final source = FakeSource(Clock());
      final prefs = InMemoryPreferencesStore();
      final container = start(source, prefs);
      await settled(container);
      final places = container.read(placesProvider.notifier);
      await places.add(telAviv);
      await places.add(tiberias);
      await places.add(telAviv); // Again: shown, not doubled.
      final saved = container.read(placesProvider).value!;
      expect(saved.places, [telAviv, tiberias]);
      expect(saved.selected, telAviv);
      expect(SavedPlaces.decode(prefs.values[PlacesController.key]).places, [
        telAviv,
        tiberias,
      ]);
    });

    test('what is kept of a place is rounded, with no more', () async {
      final prefs = InMemoryPreferencesStore();
      final container = start(FakeSource(Clock()), prefs);
      await container.read(placesProvider.notifier).add(telAviv);
      final stored = prefs.values[PlacesController.key]!;
      expect(stored, contains('32.08'));
      expect(stored, isNot(contains('32.080')));
      expect(stored, isNot(contains('34.780')));
      final place = (jsonDecode(stored) as Map)['places'][0] as Map;
      expect(place.keys.toSet(), {
        'id',
        'name',
        'region',
        'country',
        'lat',
        'lon',
      });
    });

    test(
      'removing a place drops its kept forecast, and shows the next',
      () async {
        final source = FakeSource(Clock());
        final prefs = storeWith([telAviv, tiberias]);
        final container = start(source, prefs);
        await settled(container);
        expect(prefs.values[ForecastCache.keyOf(telAviv.id)], isNotEmpty);

        await container.read(placesProvider.notifier).remove(telAviv.id);
        final weather = await settled(container);
        expect(prefs.values[ForecastCache.keyOf(telAviv.id)], isEmpty);
        expect(weather.value!.place, tiberias);
        expect(container.read(placesProvider).value!.places, [tiberias]);
      },
    );

    test('removing the last place leaves nothing to ask about', () async {
      final source = FakeSource(Clock());
      final container = start(source, storeWith([telAviv]));
      await settled(container);
      await container.read(placesProvider.notifier).remove(telAviv.id);
      expect((await settled(container)).value, isNull);
      expect(source.asked, hasLength(1));
    });

    test('a removed place goes back where it was', () async {
      final container = start(
        FakeSource(Clock()),
        storeWith([telAviv, tiberias]),
      );
      await settled(container);
      final places = container.read(placesProvider.notifier);
      await places.remove(telAviv.id);
      await places.restore(telAviv, at: 0, select: true);
      final saved = container.read(placesProvider).value!;
      expect(saved.places, [telAviv, tiberias]);
      expect(saved.selected, telAviv);
    });

    test('a list nobody can read counts as empty', () {
      expect(SavedPlaces.decode(null).places, isEmpty);
      expect(SavedPlaces.decode('').places, isEmpty);
      expect(SavedPlaces.decode('{"places":').places, isEmpty);
      expect(SavedPlaces.decode('[1,2]').places, isEmpty);
      expect(
        SavedPlaces.decode('{"places":[{"id":"x"},7],"selected":3}').places,
        isEmpty,
      );
    });

    test('the list stays short', () async {
      final container = start(FakeSource(Clock()), InMemoryPreferencesStore());
      final places = container.read(placesProvider.notifier);
      for (var i = 0; i < PlacesController.most + 2; i++) {
        await places.add(
          Place(id: '$i', name: 'Town $i', latitude: 1, longitude: 2),
        );
      }
      final saved = container.read(placesProvider).value!;
      expect(saved.places, hasLength(PlacesController.most));
      expect(saved.places.first.id, '2');
      expect(saved.selected!.id, '${PlacesController.most + 1}');
    });
  });

  group('units', () {
    test('metric until chosen otherwise, and remembered', () async {
      final prefs = InMemoryPreferencesStore();
      final container = start(FakeSource(Clock()), prefs);
      expect(container.read(unitsProvider), const Units());
      await container
          .read(unitsProvider.notifier)
          .set(const Units(temperature: TemperatureUnit.fahrenheit));
      expect(prefs.values[UnitsController.key], 'fahrenheit,kmh,mm');

      final next = start(FakeSource(Clock()), prefs);
      next.read(unitsProvider);
      await Future<void>.delayed(Duration.zero);
      expect(next.read(unitsProvider).temperature, TemperatureUnit.fahrenheit);
    });

    test('a choice made before the stored one is read is kept', () async {
      final prefs = storeWith(const [], units: 'fahrenheit,mph,inch');
      final container = start(FakeSource(Clock()), prefs);
      container.read(unitsProvider);
      await container
          .read(unitsProvider.notifier)
          .set(const Units(wind: WindUnit.ms));
      await Future<void>.delayed(Duration.zero);
      expect(container.read(unitsProvider), const Units(wind: WindUnit.ms));
    });

    test('changing units asks the source nothing', () async {
      final source = FakeSource(Clock());
      final container = start(source, storeWith([telAviv]));
      await settled(container);
      await container
          .read(unitsProvider.notifier)
          .set(const Units(temperature: TemperatureUnit.fahrenheit));
      await settled(container);
      expect(source.asked, hasLength(1));
    });
  });
}
