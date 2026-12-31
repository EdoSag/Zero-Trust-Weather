import 'package:flutter/foundation.dart';

/// The source always answers in °C, km/h and millimetres (so that a request
/// says nothing about the person asking). These turn that into what the
/// user picked in Settings, on the device.
enum TemperatureUnit {
  celsius,
  fahrenheit;

  double fromCelsius(double c) => switch (this) {
    celsius => c,
    fahrenheit => c * 9 / 5 + 32,
  };
}

enum WindUnit {
  kmh,
  ms,
  mph,
  knots;

  double fromKmh(double kmh) => switch (this) {
    WindUnit.kmh => kmh,
    ms => kmh / 3.6,
    mph => kmh / 1.609344,
    knots => kmh / 1.852,
  };
}

enum PrecipitationUnit {
  mm,
  inch;

  double fromMm(double mm) => switch (this) {
    PrecipitationUnit.mm => mm,
    inch => mm / 25.4,
  };
}

@immutable
class Units {
  const Units({
    this.temperature = TemperatureUnit.celsius,
    this.wind = WindUnit.kmh,
    this.precipitation = PrecipitationUnit.mm,
  });

  final TemperatureUnit temperature;
  final WindUnit wind;
  final PrecipitationUnit precipitation;

  Units copyWith({
    TemperatureUnit? temperature,
    WindUnit? wind,
    PrecipitationUnit? precipitation,
  }) => Units(
    temperature: temperature ?? this.temperature,
    wind: wind ?? this.wind,
    precipitation: precipitation ?? this.precipitation,
  );

  /// "celsius,kmh,mm", as kept in the settings.
  String encode() => '${temperature.name},${wind.name},${precipitation.name}';

  /// Anything unreadable falls back to the default for that part.
  static Units decode(String? stored) {
    final parts = (stored ?? '').split(',');
    T pick<T extends Enum>(int i, List<T> values, T fallback) {
      if (i >= parts.length) return fallback;
      for (final v in values) {
        if (v.name == parts[i]) return v;
      }
      return fallback;
    }

    return Units(
      temperature: pick(0, TemperatureUnit.values, TemperatureUnit.celsius),
      wind: pick(1, WindUnit.values, WindUnit.kmh),
      precipitation: pick(2, PrecipitationUnit.values, PrecipitationUnit.mm),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Units &&
      other.temperature == temperature &&
      other.wind == wind &&
      other.precipitation == precipitation;

  @override
  int get hashCode => Object.hash(temperature, wind, precipitation);
}
