import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_weather/weather/conditions.dart';
import 'package:zerotrust_weather/weather/models.dart';
import 'package:zerotrust_weather/weather/units.dart';

import '../support/app.dart';

void main() {
  group('places', () {
    test('coordinates are rounded to two decimals', () {
      expect(roundCoordinate(32.08088), 32.08);
      expect(roundCoordinate(34.78557), 34.79);
      expect(roundCoordinate(-0.004), 0);
      expect(roundCoordinate(-33.8688), -33.87);
    });

    test('kept and read back the same', () {
      final back = Place.fromJson(jsonDecode(jsonEncode(telAviv.toJson())));
      expect(back, telAviv);
      expect(back!.region, 'Tel Aviv District');
      expect(back.whereabouts, 'Tel Aviv District, Israel');
    });

    test('a region of the same name is not said twice', () {
      final place = Place(
        id: '1',
        name: 'Luxembourg',
        region: 'Luxembourg',
        country: 'Luxembourg',
        latitude: 49.61,
        longitude: 6.13,
      );
      expect(place.whereabouts, '');
    });

    test('what is not a place is none', () {
      expect(Place.fromJson(null), isNull);
      expect(Place.fromJson('x'), isNull);
      expect(Place.fromJson({'id': 'a', 'name': 'b'}), isNull);
      expect(
        Place.fromJson({'id': 1, 'name': 'b', 'lat': 1, 'lon': 2}),
        isNull,
      );
    });
  });

  group('a forecast', () {
    test('kept and read back the same', () {
      final forecast = forecastAt(noon);
      final back = Forecast.fromJson(
        jsonDecode(jsonEncode(forecast.toJson())),
      )!;
      expect(back.fetchedAt, forecast.fetchedAt);
      expect(back.utcOffsetSeconds, israelOffset);
      expect(back.current.time, forecast.current.time);
      expect(back.current.temperature, 18.4);
      expect(back.current.windGusts, 31.7);
      expect(back.hours, hasLength(forecast.hours.length));
      expect(back.hours[3].precipitationChance, 60);
      expect(back.hours[5].isDay, isFalse);
      expect(back.days, hasLength(7));
      expect(back.days.first.sunset, DateTime.utc(2026, 12, 15, 16, 38));
      expect(back.days[2].precipitation, 12.4);
    });

    test('what another version wrote is not read', () {
      final json = forecastAt(noon).toJson()..['v'] = 2;
      expect(Forecast.fromJson(json), isNull);
      expect(Forecast.fromJson(null), isNull);
      expect(Forecast.fromJson({'v': 1}), isNull);
    });

    test('is new for half an hour', () {
      final forecast = forecastAt(noon);
      expect(forecast.isFresh(noon), isTrue);
      expect(forecast.isFresh(noon.add(const Duration(minutes: 29))), isTrue);
      expect(forecast.isFresh(noon.add(const Duration(minutes: 30))), isFalse);
      // A clock set back is no reason to trust it for ever.
      expect(
        forecast.isFresh(noon.subtract(const Duration(minutes: 1))),
        isFalse,
      );
    });

    test('the place keeps its own clock, whatever the phone thinks', () {
      final forecast = forecastAt(noon);
      expect(forecast.placeTime(noon), DateTime.utc(2026, 12, 15, 12, 20));
      // The same moment, said in another time zone, is the same moment.
      final elsewhere = noon.toLocal();
      expect(forecast.placeTime(elsewhere), DateTime.utc(2026, 12, 15, 12, 20));
    });

    test('"now" is what the source sent, for a while', () {
      final forecast = forecastAt(noon);
      expect(forecast.nowAt(noon), same(forecast.current));
      expect(
        forecast.nowAt(noon.add(const Duration(minutes: 74))),
        same(forecast.current),
      );
    });

    test('later, "now" is the forecast\'s hour for that moment', () {
      final forecast = forecastAt(noon);
      final later = forecast.nowAt(noon.add(const Duration(hours: 3)))!;
      expect(later.time, DateTime.utc(2026, 12, 15, 15));
      expect(later.code, 61);
    });

    test('once the kept hours run out there is no "now"', () {
      final forecast = forecastAt(noon);
      expect(forecast.nowAt(noon.add(const Duration(days: 4))), isNull);
    });

    test('the hours start at this one, 24 of them', () {
      final forecast = forecastAt(noon);
      final hours = forecast.hoursFrom(noon);
      expect(hours, hasLength(24));
      expect(hours.first.time, DateTime.utc(2026, 12, 15, 12));
      expect(hours.last.time, DateTime.utc(2026, 12, 16, 11));
      final later = forecast.hoursFrom(noon.add(const Duration(hours: 2)));
      expect(later.first.time, DateTime.utc(2026, 12, 15, 14));
    });

    test('the days start at today at the place', () {
      final forecast = forecastAt(noon);
      expect(forecast.daysFrom(noon), hasLength(7));
      // 23:20 UTC is already tomorrow in Israel.
      final late = forecast.daysFrom(DateTime.utc(2026, 12, 15, 23, 20));
      expect(late, hasLength(6));
      expect(late.first.date, DateTime.utc(2026, 12, 16));
    });
  });

  group('weather codes', () {
    test('every code the source documents has its own words', () {
      const documented = [
        0, 1, 2, 3, 45, 48, 51, 53, 55, 56, 57, 61, 63, 65, 66, 67, //
        71, 73, 75, 77, 80, 81, 82, 85, 86, 95, 96, 99,
      ];
      final kinds = {for (final c in documented) WeatherKind.fromCode(c)};
      expect(kinds, hasLength(documented.length));
      expect(kinds, isNot(contains(WeatherKind.unknown)));
      expect(kinds.length, WeatherKind.values.length - 1);
    });

    test('anything else is unknown, not a guess', () {
      expect(WeatherKind.fromCode(null), WeatherKind.unknown);
      expect(WeatherKind.fromCode(4), WeatherKind.unknown);
      expect(WeatherKind.fromCode(100), WeatherKind.unknown);
    });

    test('a clear night shows no sun', () {
      expect(
        WeatherKind.clear.icon(isDay: false),
        isNot(WeatherKind.clear.icon(isDay: true)),
      );
    });
  });

  group('units', () {
    test('temperature', () {
      expect(TemperatureUnit.celsius.fromCelsius(21.5), 21.5);
      expect(TemperatureUnit.fahrenheit.fromCelsius(0), 32);
      expect(TemperatureUnit.fahrenheit.fromCelsius(100), 212);
      expect(TemperatureUnit.fahrenheit.fromCelsius(-40), -40);
    });

    test('wind', () {
      expect(WindUnit.kmh.fromKmh(36), 36);
      expect(WindUnit.ms.fromKmh(36), 10);
      expect(WindUnit.mph.fromKmh(160.9344), closeTo(100, 1e-9));
      expect(WindUnit.knots.fromKmh(18.52), closeTo(10, 1e-9));
    });

    test('rain', () {
      expect(PrecipitationUnit.mm.fromMm(12.4), 12.4);
      expect(PrecipitationUnit.inch.fromMm(25.4), 1);
    });

    test('kept and read back the same', () {
      const units = Units(
        temperature: TemperatureUnit.fahrenheit,
        wind: WindUnit.knots,
        precipitation: PrecipitationUnit.inch,
      );
      expect(units.encode(), 'fahrenheit,knots,inch');
      expect(Units.decode(units.encode()), units);
    });

    test('anything unreadable is the default for that part', () {
      expect(Units.decode(null), const Units());
      expect(Units.decode(''), const Units());
      expect(Units.decode('kelvin,mph'), const Units(wind: WindUnit.mph));
    });
  });
}
