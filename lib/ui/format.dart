import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/l10n.dart';
import '../weather/conditions.dart';
import '../weather/units.dart';
import '../weather/weather_source.dart';

/// What stands where a value is missing.
const String noValue = '–';

/// Keeps a number with its sign and unit in one left-to-right piece inside
/// a Hebrew sentence, so that "-3°" doesn't come out as "3-°".
String ltr(String text) => '\u2066$text\u2069';

/// "21°", in the unit picked in Settings. [celsius] is what the source
/// sent.
String temperatureText(double? celsius, Units units) {
  if (celsius == null) return noValue;
  return ltr('${units.temperature.fromCelsius(celsius).round()}°');
}

/// "14 km/h".
String windText(AppL10n l, double? kmh, Units units) {
  if (kmh == null) return noValue;
  final unit = switch (units.wind) {
    WindUnit.kmh => l.unitKmh,
    WindUnit.ms => l.unitMs,
    WindUnit.mph => l.unitMph,
    WindUnit.knots => l.unitKnots,
  };
  return l.valueWithUnit('${units.wind.fromKmh(kmh).round()}', unit);
}

/// "2.4 mm" or "0.09 in".
String precipitationText(AppL10n l, double? mm, Units units) {
  if (mm == null) return noValue;
  final value = units.precipitation.fromMm(mm);
  final (text, unit) = switch (units.precipitation) {
    PrecipitationUnit.mm => (
      value == 0 || value >= 10 ? '${value.round()}' : value.toStringAsFixed(1),
      l.unitMm,
    ),
    PrecipitationUnit.inch => (
      value == 0 ? '0' : value.toStringAsFixed(2),
      l.unitInch,
    ),
  };
  return l.valueWithUnit(text, unit);
}

String percentText(int? percent) =>
    percent == null ? noValue : ltr('$percent%');

/// "From the north-west", for the direction the wind comes from.
String? windFromText(AppL10n l, int? degrees) {
  if (degrees == null) return null;
  return switch (((degrees % 360) / 45).round() % 8) {
    0 => l.windFromN,
    1 => l.windFromNE,
    2 => l.windFromE,
    3 => l.windFromSE,
    4 => l.windFromS,
    5 => l.windFromSW,
    6 => l.windFromW,
    _ => l.windFromNW,
  };
}

/// The words for a weather code.
String skyText(AppL10n l, int? code) => switch (WeatherKind.fromCode(code)) {
  WeatherKind.clear => l.skyClear,
  WeatherKind.mainlyClear => l.skyMainlyClear,
  WeatherKind.partlyCloudy => l.skyPartlyCloudy,
  WeatherKind.overcast => l.skyOvercast,
  WeatherKind.fog => l.skyFog,
  WeatherKind.rimeFog => l.skyRimeFog,
  WeatherKind.drizzleLight => l.skyDrizzleLight,
  WeatherKind.drizzle => l.skyDrizzle,
  WeatherKind.drizzleDense => l.skyDrizzleDense,
  WeatherKind.freezingDrizzleLight => l.skyFreezingDrizzleLight,
  WeatherKind.freezingDrizzleDense => l.skyFreezingDrizzleDense,
  WeatherKind.rainLight => l.skyRainLight,
  WeatherKind.rain => l.skyRain,
  WeatherKind.rainHeavy => l.skyRainHeavy,
  WeatherKind.freezingRainLight => l.skyFreezingRainLight,
  WeatherKind.freezingRainHeavy => l.skyFreezingRainHeavy,
  WeatherKind.snowLight => l.skySnowLight,
  WeatherKind.snow => l.skySnow,
  WeatherKind.snowHeavy => l.skySnowHeavy,
  WeatherKind.snowGrains => l.skySnowGrains,
  WeatherKind.showersLight => l.skyShowersLight,
  WeatherKind.showers => l.skyShowers,
  WeatherKind.showersViolent => l.skyShowersViolent,
  WeatherKind.snowShowersLight => l.skySnowShowersLight,
  WeatherKind.snowShowersHeavy => l.skySnowShowersHeavy,
  WeatherKind.thunderstorm => l.skyThunderstorm,
  WeatherKind.thunderstormHail => l.skyThunderstormHail,
  WeatherKind.thunderstormHeavyHail => l.skyThunderstormHeavyHail,
  WeatherKind.unknown => l.skyUnknown,
};

/// What to say when the source could not be asked.
String failureText(AppL10n l, WeatherFailure failure) => switch (failure.kind) {
  WeatherFailureKind.unreachable => l.failedUnreachable,
  WeatherFailureKind.busy => l.failedBusy,
  WeatherFailureKind.badAnswer => l.failedBadAnswer,
};

/// "14:00" or "2:00 PM", as the phone is set. [time] carries the clock to
/// show in its own fields (see `Conditions.time`).
String clockText(BuildContext context, DateTime? time) {
  if (time == null) return noValue;
  return ltr(
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: time.hour, minute: time.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    ),
  );
}

/// "Wednesday", in the app's language.
String weekdayText(BuildContext context, DateTime date) => DateFormat.EEEE(
  Localizations.localeOf(context).toLanguageTag(),
).format(date);

/// "Dec 14", in the app's language.
String shortDateText(BuildContext context, DateTime date) => DateFormat.MMMd(
  Localizations.localeOf(context).toLanguageTag(),
).format(date);
