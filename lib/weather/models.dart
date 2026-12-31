import 'package:flutter/foundation.dart';

/// A coordinate as the app keeps and sends it: two decimals, which is about
/// a kilometre. Enough for a forecast, and not a street address.
double roundCoordinate(double value) => (value * 100).roundToDouble() / 100;

/// A town (or any named spot) the user picked from the search.
@immutable
class Place {
  Place({
    required this.id,
    required this.name,
    this.region,
    this.country,
    required double latitude,
    required double longitude,
  }) : latitude = roundCoordinate(latitude),
       longitude = roundCoordinate(longitude);

  /// The source's own id for the place. Only kept on the device, to tell
  /// two places apart; it is never sent back.
  final String id;
  final String name;

  /// The state, district or province, when the source knows one.
  final String? region;
  final String? country;

  /// Rounded, see [roundCoordinate].
  final double latitude;
  final double longitude;

  /// "Tel Aviv District, Israel": what tells two places of one name apart.
  String get whereabouts => [
    for (final part in [region, country])
      if (part != null && part.isNotEmpty && part != name) part,
  ].join(', ');

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    if (region != null) 'region': region,
    if (country != null) 'country': country,
    'lat': latitude,
    'lon': longitude,
  };

  /// Null when [json] is not a place this app wrote.
  static Place? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final lat = json['lat'];
    final lon = json['lon'];
    if (id is! String || name is! String || lat is! num || lon is! num) {
      return null;
    }
    final region = json['region'];
    final country = json['country'];
    return Place(
      id: id,
      name: name,
      region: region is String ? region : null,
      country: country is String ? country : null,
      latitude: lat.toDouble(),
      longitude: lon.toDouble(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Place &&
      other.id == id &&
      other.name == name &&
      other.region == region &&
      other.country == country &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode =>
      Object.hash(id, name, region, country, latitude, longitude);

  @override
  String toString() => 'Place($id, $name, $latitude, $longitude)';
}

/// The weather at one moment: now, or one hour of the forecast. Always in
/// metric units (°C, km/h, mm), as the source sends it; the screen converts.
/// Anything the source left out is null.
@immutable
class Conditions {
  const Conditions({
    required this.time,
    this.temperature,
    this.feelsLike,
    this.humidity,
    this.precipitation,
    this.precipitationChance,
    this.code,
    this.isDay = true,
    this.windSpeed,
    this.windDirection,
    this.windGusts,
  });

  /// The clock at the place, kept as a UTC [DateTime] so that the phone's
  /// own time zone never shifts it. See [Forecast.placeTime].
  final DateTime time;
  final double? temperature;
  final double? feelsLike;

  /// Percent.
  final int? humidity;

  /// Millimetres in that hour.
  final double? precipitation;

  /// Percent. Only hours of the forecast have it.
  final int? precipitationChance;

  /// The WMO weather code, see conditions.dart.
  final int? code;
  final bool isDay;

  /// km/h.
  final double? windSpeed;

  /// Degrees, where the wind comes from.
  final int? windDirection;
  final double? windGusts;

  Map<String, Object?> toJson() => {
    't': _wall(time),
    'c': ?temperature,
    'f': ?feelsLike,
    'h': ?humidity,
    'p': ?precipitation,
    'pc': ?precipitationChance,
    'w': ?code,
    'd': isDay ? 1 : 0,
    'ws': ?windSpeed,
    'wd': ?windDirection,
    'wg': ?windGusts,
  };

  static Conditions? fromJson(Object? json) {
    if (json is! Map) return null;
    final time = _parseWall(json['t']);
    if (time == null) return null;
    return Conditions(
      time: time,
      temperature: _double(json['c']),
      feelsLike: _double(json['f']),
      humidity: _int(json['h']),
      precipitation: _double(json['p']),
      precipitationChance: _int(json['pc']),
      code: _int(json['w']),
      isDay: json['d'] != 0,
      windSpeed: _double(json['ws']),
      windDirection: _int(json['wd']),
      windGusts: _double(json['wg']),
    );
  }
}

/// One day of the forecast, in metric units.
@immutable
class DayForecast {
  const DayForecast({
    required this.date,
    this.code,
    this.high,
    this.low,
    this.precipitation,
    this.precipitationChance,
    this.windMax,
    this.sunrise,
    this.sunset,
    this.uvMax,
  });

  /// Midnight at the place, as a UTC [DateTime] (see [Conditions.time]).
  final DateTime date;
  final int? code;
  final double? high;
  final double? low;

  /// Millimetres over the day.
  final double? precipitation;

  /// Percent, the highest of the day.
  final int? precipitationChance;
  final double? windMax;
  final DateTime? sunrise;
  final DateTime? sunset;
  final double? uvMax;

  Map<String, Object?> toJson() => {
    't': _wall(date),
    'w': ?code,
    'hi': ?high,
    'lo': ?low,
    'p': ?precipitation,
    'pc': ?precipitationChance,
    'ws': ?windMax,
    if (sunrise != null) 'sr': _wall(sunrise!),
    if (sunset != null) 'ss': _wall(sunset!),
    'uv': ?uvMax,
  };

  static DayForecast? fromJson(Object? json) {
    if (json is! Map) return null;
    final date = _parseWall(json['t']);
    if (date == null) return null;
    return DayForecast(
      date: date,
      code: _int(json['w']),
      high: _double(json['hi']),
      low: _double(json['lo']),
      precipitation: _double(json['p']),
      precipitationChance: _int(json['pc']),
      windMax: _double(json['ws']),
      sunrise: _parseWall(json['sr']),
      sunset: _parseWall(json['ss']),
      uvMax: _double(json['uv']),
    );
  }
}

/// What the source answered for one place.
@immutable
class Forecast {
  const Forecast({
    required this.fetchedAt,
    required this.utcOffsetSeconds,
    required this.current,
    required this.hours,
    required this.days,
  });

  /// When the app got it (a real moment, in UTC).
  final DateTime fetchedAt;

  /// The place's own offset from UTC, from the source. The phone's time
  /// zone plays no part: a forecast for Tokyo reads in Tokyo's time.
  final int utcOffsetSeconds;
  final Conditions current;
  final List<Conditions> hours;
  final List<DayForecast> days;

  /// How long a forecast counts as new. Opening the app again within this
  /// time asks the source nothing.
  static const Duration freshFor = Duration(minutes: 30);

  /// How long the "now" the source sent stands for now.
  static const Duration _currentFor = Duration(minutes: 75);

  /// The clock at the place at the moment [now], as a UTC [DateTime].
  DateTime placeTime(DateTime now) =>
      now.toUtc().add(Duration(seconds: utcOffsetSeconds));

  bool isFresh(DateTime now) {
    final age = now.toUtc().difference(fetchedAt);
    return !age.isNegative && age < freshFor;
  }

  /// The weather to show as "now". From a forecast kept for a while (no
  /// connection, say) it is the forecast's hour for this moment, and null
  /// once the kept hours have run out.
  Conditions? nowAt(DateTime now) {
    final age = now.toUtc().difference(fetchedAt);
    if (!age.isNegative && age < _currentFor) return current;
    final hour = _hourOf(placeTime(now));
    for (final h in hours) {
      if (h.time == hour) return h;
    }
    return null;
  }

  /// The hours from this one on, [count] at most.
  List<Conditions> hoursFrom(DateTime now, {int count = 24}) {
    final hour = _hourOf(placeTime(now));
    return hours.where((h) => !h.time.isBefore(hour)).take(count).toList();
  }

  /// Today at the place and the days after it.
  List<DayForecast> daysFrom(DateTime now) {
    final local = placeTime(now);
    final today = DateTime.utc(local.year, local.month, local.day);
    return days.where((d) => !d.date.isBefore(today)).toList();
  }

  Map<String, Object?> toJson() => {
    'v': 1,
    'at': fetchedAt.toUtc().millisecondsSinceEpoch,
    'off': utcOffsetSeconds,
    'now': current.toJson(),
    'hours': [for (final h in hours) h.toJson()],
    'days': [for (final d in days) d.toJson()],
  };

  /// Null when [json] is not a forecast this version wrote.
  static Forecast? fromJson(Object? json) {
    if (json is! Map || json['v'] != 1) return null;
    final at = json['at'];
    final offset = json['off'];
    final current = Conditions.fromJson(json['now']);
    final hours = json['hours'];
    final days = json['days'];
    if (at is! int ||
        offset is! int ||
        current == null ||
        hours is! List ||
        days is! List) {
      return null;
    }
    return Forecast(
      fetchedAt: DateTime.fromMillisecondsSinceEpoch(at, isUtc: true),
      utcOffsetSeconds: offset,
      current: current,
      hours: [for (final h in hours) ?Conditions.fromJson(h)],
      days: [for (final d in days) ?DayForecast.fromJson(d)],
    );
  }
}

DateTime _hourOf(DateTime t) => DateTime.utc(t.year, t.month, t.day, t.hour);

/// "2026-12-15T21:00", the form the source uses for a clock at the place.
String _wall(DateTime t) => t.toIso8601String().substring(0, 16);

/// Reads "2026-12-15T21:00" or "2026-12-15" as a clock at the place, kept
/// as a UTC [DateTime]. Null for anything else.
DateTime? parseWallTime(Object? value) => _parseWall(value);

DateTime? _parseWall(Object? value) {
  if (value is! String) return null;
  final m = RegExp(
    r'^(\d{4})-(\d{2})-(\d{2})(?:T(\d{2}):(\d{2}))?',
  ).firstMatch(value);
  if (m == null) return null;
  return DateTime.utc(
    int.parse(m[1]!),
    int.parse(m[2]!),
    int.parse(m[3]!),
    m[4] == null ? 0 : int.parse(m[4]!),
    m[5] == null ? 0 : int.parse(m[5]!),
  );
}

double? _double(Object? v) => v is num ? v.toDouble() : null;

int? _int(Object? v) => v is num ? v.round() : null;
