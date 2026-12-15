import 'package:flutter/material.dart';

/// What the sky is doing, from the WMO weather code the source sends
/// (WMO code table 4677, the part Open-Meteo uses).
enum WeatherKind {
  clear,
  mainlyClear,
  partlyCloudy,
  overcast,
  fog,
  rimeFog,
  drizzleLight,
  drizzle,
  drizzleDense,
  freezingDrizzleLight,
  freezingDrizzleDense,
  rainLight,
  rain,
  rainHeavy,
  freezingRainLight,
  freezingRainHeavy,
  snowLight,
  snow,
  snowHeavy,
  snowGrains,
  showersLight,
  showers,
  showersViolent,
  snowShowersLight,
  snowShowersHeavy,
  thunderstorm,
  thunderstormHail,
  thunderstormHeavyHail,

  /// No code, or one this version doesn't know.
  unknown;

  static WeatherKind fromCode(int? code) => switch (code) {
    0 => clear,
    1 => mainlyClear,
    2 => partlyCloudy,
    3 => overcast,
    45 => fog,
    48 => rimeFog,
    51 => drizzleLight,
    53 => drizzle,
    55 => drizzleDense,
    56 => freezingDrizzleLight,
    57 => freezingDrizzleDense,
    61 => rainLight,
    63 => rain,
    65 => rainHeavy,
    66 => freezingRainLight,
    67 => freezingRainHeavy,
    71 => snowLight,
    73 => snow,
    75 => snowHeavy,
    77 => snowGrains,
    80 => showersLight,
    81 => showers,
    82 => showersViolent,
    85 => snowShowersLight,
    86 => snowShowersHeavy,
    95 => thunderstorm,
    96 => thunderstormHail,
    99 => thunderstormHeavyHail,
    _ => unknown,
  };

  /// The picture for it. [isDay] picks sun or moon where the sky shows.
  IconData icon({bool isDay = true}) => switch (this) {
    clear || mainlyClear => isDay ? Icons.wb_sunny : Icons.nightlight_round,
    partlyCloudy => isDay ? Icons.wb_cloudy : Icons.nights_stay,
    overcast => Icons.cloud,
    fog || rimeFog => Icons.foggy,
    drizzleLight || drizzle || drizzleDense => Icons.grain,
    freezingDrizzleLight ||
    freezingDrizzleDense ||
    freezingRainLight ||
    freezingRainHeavy => Icons.severe_cold,
    rainLight || rain || rainHeavy => Icons.water_drop,
    showersLight || showers || showersViolent => Icons.umbrella,
    snowLight ||
    snow ||
    snowHeavy ||
    snowGrains ||
    snowShowersLight ||
    snowShowersHeavy => Icons.ac_unit,
    thunderstorm ||
    thunderstormHail ||
    thunderstormHeavyHail => Icons.thunderstorm,
    unknown => Icons.help_outline,
  };
}
