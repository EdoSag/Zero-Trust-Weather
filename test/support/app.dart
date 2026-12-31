import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_weather/app/providers.dart';
import 'package:zerotrust_weather/app/weather_config.dart';
import 'package:zerotrust_weather/l10n/l10n.dart';
import 'package:zerotrust_weather/ui/weather_home.dart';
import 'package:zerotrust_weather/weather/models.dart';
import 'package:zerotrust_weather/weather/open_meteo.dart';
import 'package:zerotrust_weather/weather/weather_source.dart';

/// Logical sizes: a Pixel 10 Pro and the smallest phone still in use.
const pixel = Size(412, 915);
const smallPhone = Size(320, 568);

const hebrew = Locale('he');

Finder key(String name) => find.byKey(Key(name));

void window(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Two hours ahead of UTC, as Israel is in winter.
const israelOffset = 7200;

final telAviv = Place(
  id: '293397',
  name: 'Tel Aviv',
  region: 'Tel Aviv District',
  country: 'Israel',
  latitude: 32.08088,
  longitude: 34.78057,
);

final tiberias = Place(
  id: '293322',
  name: 'Tiberias',
  region: 'Northern District',
  country: 'Israel',
  latitude: 32.79221,
  longitude: 35.53124,
);

/// A Tuesday, 12:20 in Israel.
final noon = DateTime.utc(2026, 12, 15, 10, 20);

/// A clock a test can move.
class Clock {
  Clock([DateTime? now]) : now = now ?? noon;

  DateTime now;

  DateTime call() => now;

  void pass(Duration time) => now = now.add(time);
}

String _two(int n) => n.toString().padLeft(2, '0');

String _wallDate(DateTime t) => '${t.year}-${_two(t.month)}-${_two(t.day)}';

String _wall(DateTime t) => '${_wallDate(t)}T${_two(t.hour)}:${_two(t.minute)}';

/// A forecast answer in the shape Open-Meteo documents for
/// `/v1/forecast`: `current`, and `hourly` and `daily` as parallel lists
/// from midnight of today at the place, seven days of them.
///
/// The numbers are made up, and simple on purpose: the hour 13:00 of the
/// first day is 19.6°, each day's high is 20 + its index, and so on.
String forecastBody({
  required DateTime at,
  int offset = israelOffset,
  double temperature = 18.4,
  int code = 2,
  bool withDaily = true,
}) {
  final local = at.toUtc().add(Duration(seconds: offset));
  final current = DateTime.utc(
    local.year,
    local.month,
    local.day,
    local.hour,
    local.minute - local.minute % 15,
  );
  final midnight = DateTime.utc(local.year, local.month, local.day);
  final hours = [
    for (var i = 0; i < 168; i++) midnight.add(Duration(hours: i)),
  ];
  final days = [for (var i = 0; i < 7; i++) midnight.add(Duration(days: i))];
  return jsonEncode({
    'latitude': 32.0625,
    'longitude': 34.8125,
    'generationtime_ms': 0.2,
    'utc_offset_seconds': offset,
    'timezone': 'Asia/Jerusalem',
    'timezone_abbreviation': 'GMT+2',
    'elevation': 15.0,
    'current_units': {'time': 'iso8601', 'temperature_2m': '°C'},
    'current': {
      'time': _wall(current),
      'interval': 900,
      'temperature_2m': temperature,
      'relative_humidity_2m': 56,
      'apparent_temperature': temperature - 1.4,
      'is_day': 1,
      'precipitation': 0.0,
      'weather_code': code,
      'wind_speed_10m': 14.4,
      'wind_direction_10m': 315,
      'wind_gusts_10m': 31.7,
    },
    'hourly_units': {'time': 'iso8601', 'temperature_2m': '°C'},
    'hourly': {
      'time': [for (final h in hours) _wall(h)],
      'temperature_2m': [for (final h in hours) 13.1 + h.hour * 0.5],
      'relative_humidity_2m': [for (final h in hours) 50 + h.hour],
      'apparent_temperature': [for (final h in hours) 12.0 + h.hour * 0.5],
      'precipitation_probability': [
        for (final h in hours) h.hour == 15 ? 60 : 0,
      ],
      'precipitation': [for (final h in hours) h.hour == 15 ? 1.2 : 0.0],
      'weather_code': [for (final h in hours) h.hour == 15 ? 61 : 3],
      'wind_speed_10m': [for (final _ in hours) 12.0],
      'wind_direction_10m': [for (final _ in hours) 270],
      'is_day': [for (final h in hours) h.hour >= 7 && h.hour < 17 ? 1 : 0],
    },
    if (withDaily) 'daily_units': {'time': 'iso8601'},
    if (withDaily)
      'daily': {
        'time': [for (final d in days) _wallDate(d)],
        'weather_code': [0, 2, 61, 3, 95, 71, 1],
        'temperature_2m_max': [for (var i = 0; i < 7; i++) 20.0 + i],
        'temperature_2m_min': [for (var i = 0; i < 7; i++) 10.0 + i],
        'precipitation_sum': [0.0, 0.0, 12.4, 0.0, 3.1, 0.0, 0.0],
        'precipitation_probability_max': [5, 0, 90, 20, 70, 40, 0],
        'wind_speed_10m_max': [for (var i = 0; i < 7; i++) 20.0],
        'sunrise': [for (final d in days) '${_wallDate(d)}T06:33'],
        'sunset': [for (final d in days) '${_wallDate(d)}T16:38'],
        'uv_index_max': [for (var i = 0; i < 7; i++) 3.4],
      },
  });
}

/// What the app would hold after asking at [at].
Forecast forecastAt(DateTime at, {double temperature = 18.4}) =>
    OpenMeteoSource.parseForecast(
      forecastBody(at: at, temperature: temperature),
      fetchedAt: at,
    );

/// A source that answers from [forecastBody] and writes down what it was
/// asked. With [failure], it fails; with [gate], it answers only once the
/// test lets it.
class FakeSource implements WeatherSource {
  FakeSource(this.clock);

  final Clock clock;

  /// The place of every forecast asked for, in order.
  final List<Place> asked = [];

  /// The text and the language of every search, in order.
  final List<(String, String)> searches = [];

  WeatherFailure? failure;
  Completer<void>? gate;
  List<Place> results = [telAviv, tiberias];
  double temperature = 18.4;

  @override
  String get name => 'Open-Meteo.com';

  @override
  Uri get website => Uri.parse('https://open-meteo.com/');

  @override
  Future<Forecast> forecast(Place place) async {
    asked.add(place);
    await gate?.future;
    if (failure != null) throw failure!;
    return forecastAt(clock.now, temperature: temperature);
  }

  @override
  Future<List<Place>> search(String query, {required String language}) async {
    searches.add((query, language));
    await gate?.future;
    if (failure != null) throw failure!;
    return results;
  }
}

/// A settings store that already holds [places] (the first is on screen),
/// and a forecast kept for each entry of [kept].
InMemoryPreferencesStore storeWith(
  List<Place> places, {
  Map<Place, Forecast> kept = const {},
  String? units,
}) {
  final store = InMemoryPreferencesStore();
  if (places.isNotEmpty) {
    store.values[PlacesController.key] = SavedPlaces(
      places: places,
      selectedId: places.first.id,
    ).encode();
  }
  for (final MapEntry(key: place, value: forecast) in kept.entries) {
    store.values[ForecastCache.keyOf(place.id)] = jsonEncode(forecast.toJson());
  }
  if (units != null) store.values[UnitsController.key] = units;
  return store;
}

List<Override> weatherOverrides(
  WeatherSource source,
  Clock clock,
  PreferencesStore prefs,
) => [
  weatherSourceProvider.overrideWithValue(source),
  nowProvider.overrideWithValue(clock.call),
  ztPreferencesStoreProvider.overrideWithValue(prefs),
];

/// The app's home (or [home]) inside the suite's theme and languages, on a
/// fake weather source.
Widget testApp(
  FakeSource source, {
  Widget home = const WeatherHome(),
  Locale? locale,
  double textScale = 1,
  PreferencesStore? prefs,
  Brightness brightness = Brightness.light,
}) => ProviderScope(
  overrides: [
    ...weatherOverrides(
      source,
      source.clock,
      prefs ?? InMemoryPreferencesStore(),
    ),
    ztAppConfigProvider.overrideWithValue(weatherAppConfig),
    accountServiceProvider.overrideWithValue(
      AccountService(const ZtNoAccountBackend()),
    ),
  ],
  child: MaterialApp(
    theme: brightness == Brightness.light
        ? ZtTheme.light(accent: weatherAccent)
        : ZtTheme.dark(accent: weatherAccent),
    locale: locale,
    supportedLocales: ZtLanguages.supported,
    localizationsDelegates: const [AppL10n.delegate, ...ZtLanguages.delegates],
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: home,
  ),
);

/// Scrolls the page's list until [finder] is on screen.
Future<void> scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

/// The whole of [finder] is inside the window.
void expectInsideWindow(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder);
  final width = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  expect(rect.left, greaterThanOrEqualTo(0), reason: '$finder');
  expect(rect.right, lessThanOrEqualTo(width), reason: '$finder');
  expect(rect.width, greaterThan(40), reason: '$finder');
}
