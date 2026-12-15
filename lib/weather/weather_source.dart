import 'models.dart';

/// Where forecasts come from. The app talks to its source only through
/// this, so that the source can be changed (to a server of the suite's own,
/// say) without touching the screens.
abstract interface class WeatherSource {
  /// The name to show wherever the data is shown.
  String get name;

  /// The source's own page, for the credit row.
  Uri get website;

  /// Places whose name starts with [query], best match first. [language]
  /// is the language to name them in ("en", "he").
  Future<List<Place>> search(String query, {required String language});

  /// The weather now, the coming hours and the coming days at [place].
  Future<Forecast> forecast(Place place);
}

enum WeatherFailureKind {
  /// No answer: no connection, or the source could not be reached.
  unreachable,

  /// The source says this network has asked too often.
  busy,

  /// The source answered with something the app can't use.
  badAnswer,
}

class WeatherFailure implements Exception {
  const WeatherFailure(this.kind, [this.detail]);

  final WeatherFailureKind kind;

  /// For logs and tests. Not shown as is.
  final String? detail;

  @override
  String toString() =>
      'WeatherFailure(${kind.name}${detail == null ? '' : ': $detail'})';
}
