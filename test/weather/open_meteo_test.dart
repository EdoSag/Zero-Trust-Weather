import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zerotrust_weather/weather/models.dart';
import 'package:zerotrust_weather/weather/open_meteo.dart';
import 'package:zerotrust_weather/weather/weather_source.dart';

import '../support/app.dart';

/// A search answer in the shape Open-Meteo documents for `/v1/search`.
const searchBody = '''
{"results":[
 {"id":293397,"name":"Tel Aviv","latitude":32.08088,"longitude":34.78057,
  "elevation":15.0,"feature_code":"PPLA","country_code":"IL","timezone":"Asia/Jerusalem",
  "population":432892,"country_id":294640,"country":"Israel","admin1":"Tel Aviv District"},
 {"id":293397,"name":"Tel Aviv","latitude":32.08088,"longitude":34.78057,"country":"Israel"},
 {"id":4736028,"name":"Tell City","latitude":37.95144,"longitude":-86.76777,
  "country":"United States","admin1":"Indiana"},
 {"id":1,"name":"","latitude":1.0,"longitude":2.0},
 {"id":2,"name":"No coordinates"},
 "not a place"
],"generationtime_ms":0.6}''';

Matcher failsAs(WeatherFailureKind kind) => throwsA(
  isA<WeatherFailure>().having((f) => f.kind, 'kind', kind),
);

void main() {
  group('what a request carries', () {
    test('a forecast: the rounded place and a fixed list, nothing else', () {
      final uri = OpenMeteoSource.forecastUri(telAviv);
      expect(uri.scheme, 'https');
      expect(uri.host, 'api.open-meteo.com');
      expect(uri.path, '/v1/forecast');
      expect(uri.queryParameters.keys.toSet(), {
        'latitude',
        'longitude',
        'current',
        'hourly',
        'daily',
        'timezone',
        'forecast_days',
      });
      // About a kilometre: 32.08088, 34.78057 as picked from the search.
      expect(uri.queryParameters['latitude'], '32.08');
      expect(uri.queryParameters['longitude'], '34.78');
      expect(uri.queryParameters['timezone'], 'auto');
      expect(uri.queryParameters['forecast_days'], '7');
      // No units, so the answer is metric for everyone.
      expect(uri.toString(), isNot(contains('unit')));
      // No name and no id of the place, only where it is.
      expect(uri.toString(), isNot(contains('293397')));
      expect(uri.toString().toLowerCase(), isNot(contains('tel')));
    });

    test('two places a few streets apart ask the same thing', () {
      Place at(double lat, double lon) =>
          Place(id: 'x', name: 'x', latitude: lat, longitude: lon);
      expect(
        OpenMeteoSource.forecastUri(at(32.0841, 34.7812)),
        OpenMeteoSource.forecastUri(at(32.0779, 34.7768)),
      );
      expect(
        OpenMeteoSource.forecastUri(
          at(-33.8688, 151.2093),
        ).queryParameters['latitude'],
        '-33.87',
      );
    });

    test('a search: the text and the language', () {
      final uri = OpenMeteoSource.searchUri('תל אביב', language: 'he');
      expect(uri.host, 'geocoding-api.open-meteo.com');
      expect(uri.path, '/v1/search');
      expect(uri.queryParameters, {
        'name': 'תל אביב',
        'count': '10',
        'language': 'he',
        'format': 'json',
      });
    });

    test('the app adds no header of its own', () async {
      final requests = <http.Request>[];
      final client = MockClient((request) async {
        requests.add(request);
        return http.Response.bytes(
          utf8.encode(
            request.url.host.startsWith('geocoding')
                ? searchBody
                : forecastBody(at: noon),
          ),
          200,
        );
      });
      final source = OpenMeteoSource(client, now: () => noon);
      await source.forecast(telAviv);
      await source.search('Tel', language: 'en');
      expect(requests, hasLength(2));
      for (final request in requests) {
        expect(request.method, 'GET');
        expect(request.headers, isEmpty);
        expect(request.body, isEmpty);
      }
      expect(requests[0].url, OpenMeteoSource.forecastUri(telAviv));
      expect(
        requests[1].url,
        OpenMeteoSource.searchUri('Tel', language: 'en'),
      );
    });

    test('one letter is not sent at all', () async {
      var calls = 0;
      final source = OpenMeteoSource(
        MockClient((_) async {
          calls++;
          return http.Response('{}', 200);
        }),
      );
      expect(await source.search(' T ', language: 'en'), isEmpty);
      expect(await source.search('', language: 'en'), isEmpty);
      expect(calls, 0);
    });
  });

  group('reading a forecast', () {
    test('now, the hours from this one on, and seven days', () {
      final forecast = OpenMeteoSource.parseForecast(
        forecastBody(at: noon),
        fetchedAt: noon,
      );
      expect(forecast.fetchedAt, noon);
      expect(forecast.utcOffsetSeconds, israelOffset);

      final now = forecast.current;
      expect(now.time, DateTime.utc(2026, 12, 15, 12, 15));
      expect(now.temperature, 18.4);
      expect(now.feelsLike, closeTo(17.0, 0.001));
      expect(now.humidity, 56);
      expect(now.code, 2);
      expect(now.isDay, isTrue);
      expect(now.windSpeed, 14.4);
      expect(now.windDirection, 315);
      expect(now.windGusts, 31.7);

      // The hours already over (00:00 to 11:00) are not kept.
      expect(forecast.hours.first.time, DateTime.utc(2026, 12, 15, 12));
      expect(forecast.hours, hasLength(OpenMeteoSource.keptHours));
      final three = forecast.hours[3];
      expect(three.time, DateTime.utc(2026, 12, 15, 15));
      expect(three.code, 61);
      expect(three.precipitationChance, 60);
      expect(three.precipitation, 1.2);
      expect(forecast.hours[5].isDay, isFalse); // 17:00, after sunset.

      expect(forecast.days, hasLength(7));
      final today = forecast.days.first;
      expect(today.date, DateTime.utc(2026, 12, 15));
      expect(today.high, 20);
      expect(today.low, 10);
      expect(today.sunrise, DateTime.utc(2026, 12, 15, 6, 33));
      expect(today.sunset, DateTime.utc(2026, 12, 15, 16, 38));
      expect(today.uvMax, 3.4);
      expect(forecast.days[2].code, 61);
      expect(forecast.days[2].precipitation, 12.4);
      expect(forecast.days[2].precipitationChance, 90);
    });

    test('a value the source left out stays empty', () {
      final forecast = OpenMeteoSource.parseForecast(
        jsonEncode({
          'utc_offset_seconds': 0,
          'current': {'time': '2026-12-15T10:15', 'temperature_2m': null},
          'hourly': {
            'time': ['2026-12-15T10:00', '2026-12-15T11:00', 'nonsense'],
            'temperature_2m': [9.5],
          },
        }),
        fetchedAt: noon,
      );
      expect(forecast.current.temperature, isNull);
      expect(forecast.current.code, isNull);
      expect(forecast.hours, hasLength(2));
      expect(forecast.hours[0].temperature, 9.5);
      expect(forecast.hours[1].temperature, isNull);
      expect(forecast.days, isEmpty);
    });

    test('an answer that is no forecast is a bad answer', () {
      for (final body in [
        'not json',
        '[]',
        '{}',
        '{"error":true,"reason":"Latitude must be in range of -90 to 90°."}',
        '{"current":{"temperature_2m":3}}',
      ]) {
        expect(
          () => OpenMeteoSource.parseForecast(body, fetchedAt: noon),
          failsAs(WeatherFailureKind.badAnswer),
          reason: body,
        );
      }
    });
  });

  group('reading a search', () {
    test('places with a name and coordinates, each once', () {
      final places = OpenMeteoSource.parseSearch(searchBody);
      expect(places.map((p) => p.name), ['Tel Aviv', 'Tell City']);
      final first = places.first;
      expect(first.id, '293397');
      expect(first.region, 'Tel Aviv District');
      expect(first.country, 'Israel');
      // Rounded as soon as it is read, so that nothing finer is ever kept.
      expect(first.latitude, 32.08);
      expect(first.longitude, 34.78);
      expect(places[1].longitude, -86.77);
    });

    test('nothing found comes without "results"', () {
      expect(
        OpenMeteoSource.parseSearch('{"generationtime_ms":0.3}'),
        isEmpty,
      );
    });

    test('a broken answer is a bad answer', () {
      expect(
        () => OpenMeteoSource.parseSearch('<html>'),
        failsAs(WeatherFailureKind.badAnswer),
      );
    });

    test('Hebrew names arrive whole', () async {
      final source = OpenMeteoSource(
        MockClient(
          (_) async => http.Response.bytes(
            utf8.encode(
              '{"results":[{"id":293397,"name":"תל אביב",'
              '"latitude":32.08,"longitude":34.78,"country":"ישראל"}]}',
            ),
            200,
            // No charset: the default would be Latin-1.
            headers: {'content-type': 'application/json'},
          ),
        ),
      );
      final places = await source.search('תל', language: 'he');
      expect(places.single.name, 'תל אביב');
      expect(places.single.country, 'ישראל');
    });
  });

  group('when the source can not answer', () {
    OpenMeteoSource answering(int status, [String body = '{}']) =>
        OpenMeteoSource(MockClient((_) async => http.Response(body, status)));

    test('no connection', () {
      final source = OpenMeteoSource(
        MockClient((_) => throw http.ClientException('Failed host lookup')),
      );
      expect(
        source.forecast(telAviv),
        failsAs(WeatherFailureKind.unreachable),
      );
      expect(
        source.search('Tel', language: 'en'),
        failsAs(WeatherFailureKind.unreachable),
      );
    });

    test('too many requests from this network', () {
      expect(
        answering(429).forecast(telAviv),
        failsAs(WeatherFailureKind.busy),
      );
    });

    test('any other refusal', () {
      expect(
        answering(
          400,
          '{"error":true,"reason":"Cannot initialize WeatherVariable"}',
        ).forecast(telAviv),
        failsAs(WeatherFailureKind.badAnswer),
      );
      expect(
        answering(503).forecast(telAviv),
        failsAs(WeatherFailureKind.badAnswer),
      );
    });
  });
}
