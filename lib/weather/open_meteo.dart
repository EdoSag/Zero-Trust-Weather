import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'weather_source.dart';

/// Forecasts and the place search from Open-Meteo (open-meteo.com): no
/// account, no key, and its server is open source.
///
/// What a request carries, and nothing else:
///  - a forecast: the place's coordinates, rounded to two decimals;
///  - a search: the letters typed so far and the app's language.
/// No id of the phone, the app or the user, no cookie, and none of the
/// app's settings: the units are always metric and are converted on the
/// device, so two people asking about the same town send the same request.
/// Like any server, Open-Meteo sees the address the request comes from.
///
/// Open-Meteo's free service is for non-commercial use and asks for a
/// credit wherever the data is shown; the home screen and the "What ZT
/// Weather sends" page carry it. See the README.
class OpenMeteoSource implements WeatherSource {
  OpenMeteoSource(this._client, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final http.Client _client;
  final DateTime Function() _now;

  static const Duration _timeout = Duration(seconds: 15);

  /// Hours of the forecast kept from an answer. Two days are shown at
  /// most; three keep the screen useful through a day without connection.
  static const int keptHours = 72;

  @override
  String get name => 'Open-Meteo.com';

  @override
  Uri get website => Uri.parse('https://open-meteo.com/');

  /// The same for everyone who asks about [place].
  static Uri forecastUri(Place place) =>
      Uri.https('api.open-meteo.com', '/v1/forecast', {
        'latitude': place.latitude.toStringAsFixed(2),
        'longitude': place.longitude.toStringAsFixed(2),
        'current': _current.join(','),
        'hourly': _hourly.join(','),
        'daily': _daily.join(','),
        // The place's own time zone, worked out by the source from the
        // coordinates. The phone's time zone is never sent.
        'timezone': 'auto',
        'forecast_days': '7',
      });

  static Uri searchUri(String query, {required String language}) => Uri.https(
    'geocoding-api.open-meteo.com',
    '/v1/search',
    {'name': query, 'count': '10', 'language': language, 'format': 'json'},
  );

  static const _current = [
    'temperature_2m',
    'relative_humidity_2m',
    'apparent_temperature',
    'is_day',
    'precipitation',
    'weather_code',
    'wind_speed_10m',
    'wind_direction_10m',
    'wind_gusts_10m',
  ];

  static const _hourly = [
    'temperature_2m',
    'relative_humidity_2m',
    'apparent_temperature',
    'precipitation_probability',
    'precipitation',
    'weather_code',
    'wind_speed_10m',
    'wind_direction_10m',
    'is_day',
  ];

  static const _daily = [
    'weather_code',
    'temperature_2m_max',
    'temperature_2m_min',
    'precipitation_sum',
    'precipitation_probability_max',
    'wind_speed_10m_max',
    'sunrise',
    'sunset',
    'uv_index_max',
  ];

  @override
  Future<List<Place>> search(String query, {required String language}) async {
    final text = query.trim();
    // The source answers nothing for one letter, so don't send it.
    if (text.length < 2) return const [];
    return parseSearch(await _get(searchUri(text, language: language)));
  }

  @override
  Future<Forecast> forecast(Place place) async {
    final body = await _get(forecastUri(place));
    return parseForecast(body, fetchedAt: _now().toUtc());
  }

  Future<String> _get(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } on TimeoutException {
      throw const WeatherFailure(WeatherFailureKind.unreachable, 'timeout');
    } on Exception catch (e) {
      // No connection, no DNS, a broken TLS handshake: all "can't reach".
      throw WeatherFailure(WeatherFailureKind.unreachable, '${e.runtimeType}');
    }
    if (response.statusCode == 429) {
      throw const WeatherFailure(WeatherFailureKind.busy, 'HTTP 429');
    }
    if (response.statusCode != 200) {
      throw WeatherFailure(
        WeatherFailureKind.badAnswer,
        'HTTP ${response.statusCode}',
      );
    }
    // The source sends UTF-8; place names in Hebrew depend on it.
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }

  /// Reads a search answer. A result without a name or coordinates is
  /// left out; no "results" at all means nothing matched.
  static List<Place> parseSearch(String body) {
    final Object? json;
    try {
      json = jsonDecode(body);
    } on FormatException {
      throw const WeatherFailure(WeatherFailureKind.badAnswer, 'not JSON');
    }
    if (json is! Map) {
      throw const WeatherFailure(WeatherFailureKind.badAnswer, 'not an object');
    }
    final results = json['results'];
    if (results is! List) return const [];
    final places = <Place>[];
    final seen = <String>{};
    for (final r in results) {
      if (r is! Map) continue;
      final id = r['id'];
      final name = r['name'];
      final lat = r['latitude'];
      final lon = r['longitude'];
      if (id is! num || name is! String || name.isEmpty) continue;
      if (lat is! num || lon is! num) continue;
      if (!seen.add('$id')) continue;
      final region = r['admin1'];
      final country = r['country'];
      places.add(
        Place(
          id: '$id',
          name: name,
          region: region is String ? region : null,
          country: country is String ? country : null,
          latitude: lat.toDouble(),
          longitude: lon.toDouble(),
        ),
      );
    }
    return places;
  }

  /// Reads a forecast answer. A value the source left out stays null; an
  /// answer without the current weather is no forecast.
  static Forecast parseForecast(String body, {required DateTime fetchedAt}) {
    final Object? json;
    try {
      json = jsonDecode(body);
    } on FormatException {
      throw const WeatherFailure(WeatherFailureKind.badAnswer, 'not JSON');
    }
    if (json is! Map) {
      throw const WeatherFailure(WeatherFailureKind.badAnswer, 'not an object');
    }
    if (json['error'] == true) {
      throw WeatherFailure(WeatherFailureKind.badAnswer, '${json['reason']}');
    }
    final now = json['current'];
    final nowTime = now is Map ? parseWallTime(now['time']) : null;
    if (now is! Map || nowTime == null) {
      throw const WeatherFailure(WeatherFailureKind.badAnswer, 'no current');
    }
    final current = Conditions(
      time: nowTime,
      temperature: _double(now['temperature_2m']),
      feelsLike: _double(now['apparent_temperature']),
      humidity: _int(now['relative_humidity_2m']),
      precipitation: _double(now['precipitation']),
      code: _int(now['weather_code']),
      isDay: now['is_day'] != 0,
      windSpeed: _double(now['wind_speed_10m']),
      windDirection: _int(now['wind_direction_10m']),
      windGusts: _double(now['wind_gusts_10m']),
    );

    final hours = <Conditions>[];
    final hourly = json['hourly'];
    if (hourly is Map) {
      final times = _list(hourly['time']);
      final firstHour = DateTime.utc(
        nowTime.year,
        nowTime.month,
        nowTime.day,
        nowTime.hour,
      );
      for (var i = 0; i < times.length && hours.length < keptHours; i++) {
        final time = parseWallTime(times[i]);
        if (time == null || time.isBefore(firstHour)) continue;
        hours.add(
          Conditions(
            time: time,
            temperature: _double(_at(hourly['temperature_2m'], i)),
            feelsLike: _double(_at(hourly['apparent_temperature'], i)),
            humidity: _int(_at(hourly['relative_humidity_2m'], i)),
            precipitation: _double(_at(hourly['precipitation'], i)),
            precipitationChance: _int(
              _at(hourly['precipitation_probability'], i),
            ),
            code: _int(_at(hourly['weather_code'], i)),
            isDay: _at(hourly['is_day'], i) != 0,
            windSpeed: _double(_at(hourly['wind_speed_10m'], i)),
            windDirection: _int(_at(hourly['wind_direction_10m'], i)),
          ),
        );
      }
    }

    final days = <DayForecast>[];
    final daily = json['daily'];
    if (daily is Map) {
      final times = _list(daily['time']);
      for (var i = 0; i < times.length; i++) {
        final date = parseWallTime(times[i]);
        if (date == null) continue;
        days.add(
          DayForecast(
            date: date,
            code: _int(_at(daily['weather_code'], i)),
            high: _double(_at(daily['temperature_2m_max'], i)),
            low: _double(_at(daily['temperature_2m_min'], i)),
            precipitation: _double(_at(daily['precipitation_sum'], i)),
            precipitationChance: _int(
              _at(daily['precipitation_probability_max'], i),
            ),
            windMax: _double(_at(daily['wind_speed_10m_max'], i)),
            sunrise: parseWallTime(_at(daily['sunrise'], i)),
            sunset: parseWallTime(_at(daily['sunset'], i)),
            uvMax: _double(_at(daily['uv_index_max'], i)),
          ),
        );
      }
    }

    final offset = json['utc_offset_seconds'];
    return Forecast(
      fetchedAt: fetchedAt.toUtc(),
      utcOffsetSeconds: offset is num ? offset.round() : 0,
      current: current,
      hours: hours,
      days: days,
    );
  }
}

List<Object?> _list(Object? v) => v is List ? v : const [];

Object? _at(Object? list, int i) =>
    list is List && i < list.length ? list[i] : null;

double? _double(Object? v) => v is num ? v.toDouble() : null;

int? _int(Object? v) => v is num ? v.round() : null;
