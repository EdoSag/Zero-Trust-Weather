import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:zero_trust_core/zero_trust_core.dart';

import '../weather/models.dart';
import '../weather/open_meteo.dart';
import '../weather/units.dart';
import '../weather/weather_source.dart';

/// The moment it is now. Tests give their own.
final nowProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Counts the minutes the home screen has stood open. The clock itself
/// tells nobody that time has passed, so what is drawn from it (the "now",
/// the coming hours, "updated 5 minutes ago") watches this and is drawn
/// again each minute. It only redraws what the phone already holds; it
/// never asks the source for anything.
final clockTickProvider = NotifierProvider<ClockTick, int>(ClockTick.new);

class ClockTick extends Notifier<int> {
  @override
  int build() => 0;

  void tick() => state++;
}

/// The app's one connection to the outside. A plain client: no cookies, no
/// ids, and the stock Dart user agent that says nothing about the phone.
final httpClientProvider = Provider<http.Client>((ref) {
  final client = http.Client();
  ref.onDispose(client.close);
  return client;
});

/// Where forecasts come from. To move the app to another source, give
/// another [WeatherSource] here.
final weatherSourceProvider = Provider<WeatherSource>(
  (ref) => OpenMeteoSource(
    ref.watch(httpClientProvider),
    now: ref.watch(nowProvider),
  ),
);

/// °C or °F, and the units for wind and rain. Kept on the device only; a
/// request to the source never carries them.
class UnitsController extends Notifier<Units> {
  static const key = 'weather_units';
  bool _chosen = false;

  @override
  Units build() {
    _load();
    return const Units();
  }

  Future<void> _load() async {
    final String? stored;
    try {
      stored = await ref.read(ztPreferencesStoreProvider).read(key);
    } on Object {
      return; // Unreadable: keep the default.
    }
    if (stored == null || _chosen) return;
    state = Units.decode(stored);
  }

  Future<void> set(Units units) async {
    _chosen = true;
    state = units;
    try {
      await ref.read(ztPreferencesStoreProvider).write(key, units.encode());
    } on Object {
      // The choice holds until the app closes.
    }
  }
}

final unitsProvider = NotifierProvider<UnitsController, Units>(
  UnitsController.new,
);

/// The places the user picked, in their order, and the one on screen.
@immutable
class SavedPlaces {
  const SavedPlaces({this.places = const [], this.selectedId});

  final List<Place> places;
  final String? selectedId;

  /// The place on the home screen: the chosen one, else the first.
  Place? get selected {
    for (final p in places) {
      if (p.id == selectedId) return p;
    }
    return places.firstOrNull;
  }

  bool contains(String id) => places.any((p) => p.id == id);

  String encode() => jsonEncode({
    'places': [for (final p in places) p.toJson()],
    'selected': ?selectedId,
  });

  /// Anything unreadable counts as no places.
  static SavedPlaces decode(String? stored) {
    if (stored == null || stored.isEmpty) return const SavedPlaces();
    final Object? json;
    try {
      json = jsonDecode(stored);
    } on FormatException {
      return const SavedPlaces();
    }
    if (json is! Map) return const SavedPlaces();
    final places = json['places'];
    final selected = json['selected'];
    return SavedPlaces(
      places: [
        if (places is List)
          for (final p in places) ?Place.fromJson(p),
      ],
      selectedId: selected is String ? selected : null,
    );
  }
}

/// The list of places. It lives in the suite's settings store on this
/// device (the Android keystore's encrypted storage) and nowhere else.
class PlacesController extends AsyncNotifier<SavedPlaces> {
  static const key = 'weather_places';

  /// More than anyone follows; it keeps the stored list small.
  static const int most = 30;

  @override
  Future<SavedPlaces> build() async {
    final String? stored;
    try {
      stored = await ref.read(ztPreferencesStoreProvider).read(key);
    } on Object {
      return const SavedPlaces();
    }
    return SavedPlaces.decode(stored);
  }

  SavedPlaces get _now => state.value ?? const SavedPlaces();

  Future<void> _save(SavedPlaces next) async {
    state = AsyncData(next);
    try {
      await ref.read(ztPreferencesStoreProvider).write(key, next.encode());
    } on Object {
      // The list holds until the app closes.
    }
  }

  /// Adds [place] (once) and shows it on the home screen.
  Future<void> add(Place place) async {
    await future;
    final now = _now;
    if (now.contains(place.id)) {
      return _save(SavedPlaces(places: now.places, selectedId: place.id));
    }
    final places = [...now.places, place];
    if (places.length > most) places.removeAt(0);
    await _save(SavedPlaces(places: places, selectedId: place.id));
  }

  Future<void> select(String id) async {
    await future;
    final now = _now;
    if (!now.contains(id) || now.selected?.id == id) return;
    await _save(SavedPlaces(places: now.places, selectedId: id));
  }

  /// Takes the place off the list, with the forecast kept for it.
  Future<void> remove(String id) async {
    await future;
    final now = _now;
    if (!now.contains(id)) return;
    final shown = now.selected?.id;
    final places = [
      for (final p in now.places)
        if (p.id != id) p,
    ];
    await _save(
      SavedPlaces(places: places, selectedId: shown == id ? null : shown),
    );
    await ref.read(forecastCacheProvider).forget(id);
  }

  /// Puts a removed place back where it was ("Undo").
  Future<void> restore(
    Place place, {
    required int at,
    bool select = false,
  }) async {
    await future;
    final now = _now;
    if (now.contains(place.id)) return;
    final places = [...now.places]
      ..insert(at.clamp(0, now.places.length), place);
    await _save(
      SavedPlaces(
        places: places,
        selectedId: select ? place.id : now.selected?.id,
      ),
    );
  }
}

final placesProvider = AsyncNotifierProvider<PlacesController, SavedPlaces>(
  PlacesController.new,
);

/// The last forecast of each place, kept on the device so that opening the
/// app twice in a row asks the source once, and so that there is something
/// to read without a connection.
class ForecastCache {
  ForecastCache(this._store);

  final PreferencesStore _store;

  static String keyOf(String placeId) => 'weather_forecast_$placeId';

  Future<Forecast?> read(String placeId) async {
    try {
      final stored = await _store.read(keyOf(placeId));
      if (stored == null || stored.isEmpty) return null;
      return Forecast.fromJson(jsonDecode(stored));
    } on Object {
      return null; // Unreadable: as if there were none.
    }
  }

  Future<void> write(String placeId, Forecast forecast) async {
    try {
      await _store.write(keyOf(placeId), jsonEncode(forecast.toJson()));
    } on Object {
      // No cache this time.
    }
  }

  /// The store has no "delete", so an empty value stands for none.
  Future<void> forget(String placeId) async {
    try {
      await _store.write(keyOf(placeId), '');
    } on Object {
      // Nothing to do.
    }
  }
}

final forecastCacheProvider = Provider<ForecastCache>(
  (ref) => ForecastCache(ref.watch(ztPreferencesStoreProvider)),
);

/// What the home screen shows for the chosen place.
@immutable
class WeatherView {
  const WeatherView({
    required this.place,
    required this.forecast,
    this.failure,
  });

  final Place place;
  final Forecast forecast;

  /// Set when [forecast] is a kept one because a newer one could not be
  /// had just now.
  final WeatherFailure? failure;
}

/// The forecast of the chosen place. Null while no place is picked.
///
/// The source is asked only from here, and only while the app is open:
/// when the home screen is built or brought back and the kept forecast is
/// older than [Forecast.freshFor], and when the user pulls to refresh.
/// Nothing runs in the background.
class WeatherController extends AsyncNotifier<WeatherView?> {
  @override
  Future<WeatherView?> build() async {
    final place = await ref.watch(
      placesProvider.selectAsync((saved) => saved.selected),
    );
    if (place == null) return null;
    final cached = await ref.read(forecastCacheProvider).read(place.id);
    if (cached != null && cached.isFresh(ref.read(nowProvider)())) {
      return WeatherView(place: place, forecast: cached);
    }
    return _fetch(place, cached);
  }

  Future<WeatherView> _fetch(Place place, Forecast? kept) async {
    try {
      final forecast = await ref.read(weatherSourceProvider).forecast(place);
      await ref.read(forecastCacheProvider).write(place.id, forecast);
      return WeatherView(place: place, forecast: forecast);
    } on WeatherFailure catch (failure) {
      if (kept == null) rethrow;
      return WeatherView(place: place, forecast: kept, failure: failure);
    }
  }

  /// Asks the source again, whatever the age of what is shown. What is on
  /// screen stays there until the answer is in.
  Future<void> refresh() async {
    final shown = state.value;
    if (shown == null) {
      ref.invalidateSelf();
      await future.then<void>((_) {}, onError: (_) {});
      return;
    }
    final next = await _fetch(shown.place, shown.forecast);
    // The user may have picked another place while this was under way.
    if (ref.mounted && state.value?.place == shown.place) {
      state = AsyncData(next);
    }
  }

  /// [refresh], but only when what is shown is no longer new. For when the
  /// app comes back to the front.
  Future<void> refreshIfStale() async {
    final shown = state.value;
    if (state.isLoading) return;
    if (shown != null && shown.forecast.isFresh(ref.read(nowProvider)())) {
      return;
    }
    await refresh();
  }
}

final weatherProvider = AsyncNotifierProvider<WeatherController, WeatherView?>(
  WeatherController.new,
  // A failed request is not repeated by itself: the user asks again, or
  // the app is opened again. Nothing asks the source on a timer.
  retry: (_, _) => null,
);
