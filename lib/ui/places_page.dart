import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../app/providers.dart';
import '../l10n/l10n.dart';
import '../weather/models.dart';
import '../weather/weather_source.dart';
import 'format.dart';

/// Search for a place by name, and the list of places already picked.
///
/// This is the only way a place gets into the app: there is no "use my
/// location", because the app has no access to it.
class PlacesPage extends ConsumerStatefulWidget {
  const PlacesPage({super.key});

  /// How long the typing has to rest before the source is asked, so that a
  /// name typed in one go is one request and not one per letter.
  static const pause = Duration(milliseconds: 450);

  @override
  ConsumerState<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends ConsumerState<PlacesPage> {
  final _field = TextEditingController();
  Timer? _pause;

  /// Counts the searches, so that a slow answer to an older one is dropped.
  int _asked = 0;

  String _query = '';
  bool _searching = false;
  List<Place>? _results;
  WeatherFailure? _failure;

  @override
  void dispose() {
    _pause?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _typed(String text) {
    final query = text.trim();
    if (query == _query) return;
    _pause?.cancel();
    _asked++;
    setState(() {
      _query = query;
      _results = null;
      _failure = null;
      _searching = query.length >= 2;
    });
    if (query.length < 2) return;
    _pause = Timer(PlacesPage.pause, () => _search(query));
  }

  Future<void> _search(String query) async {
    final asked = ++_asked;
    final language = Localizations.localeOf(context).languageCode;
    List<Place>? results;
    WeatherFailure? failure;
    try {
      results = await ref
          .read(weatherSourceProvider)
          .search(query, language: language);
    } on WeatherFailure catch (e) {
      failure = e;
    }
    if (!mounted || asked != _asked) return;
    setState(() {
      _searching = false;
      _results = results;
      _failure = failure;
    });
  }

  void _clear() {
    _field.clear();
    _typed('');
  }

  Future<void> _pick(Place place) async {
    await ref.read(placesProvider.notifier).add(place);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _show(Place place) async {
    await ref.read(placesProvider.notifier).select(place.id);
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _remove(SavedPlaces saved, Place place) async {
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final places = ref.read(placesProvider.notifier);
    final at = saved.places.indexOf(place);
    final wasShown = saved.selected?.id == place.id;
    await places.remove(place.id);
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(l.placeRemoved(place.name)),
          action: SnackBarAction(
            label: l.undo,
            onPressed: () => places.restore(place, at: at, select: wasShown),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final saved = ref.watch(placesProvider).value ?? const SavedPlaces();
    final dim = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.placesTitle)),
      body: ZtReadableListView(
        maxWidth: ZtLayout.formWidth,
        padding: const EdgeInsets.all(ZtSpacing.md),
        children: [
          TextField(
            key: const Key('places-search'),
            controller: _field,
            onChanged: _typed,
            textInputAction: TextInputAction.search,
            autocorrect: false,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l.searchHint,
              border: const OutlineInputBorder(),
              suffixIcon: _query.isEmpty && _field.text.isEmpty
                  ? null
                  : IconButton(
                      key: const Key('places-search-clear'),
                      tooltip: l.searchClear,
                      icon: const Icon(Icons.close),
                      onPressed: _clear,
                    ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
            child: Text(
              l.searchNote,
              key: const Key('places-note'),
              style: dim,
            ),
          ),
          if (_query.isNotEmpty) ..._found(l, saved) else ..._saved(l, saved),
        ],
      ),
    );
  }

  /// What the search came to.
  List<Widget> _found(AppL10n l, SavedPlaces saved) {
    if (_query.length < 2) {
      return [Text(l.searchMin, key: const Key('places-min'))];
    }
    if (_searching) {
      return const [
        Padding(
          padding: EdgeInsets.all(ZtSpacing.lg),
          child: Center(
            child: CircularProgressIndicator(key: Key('places-searching')),
          ),
        ),
      ];
    }
    if (_failure case final failure?) {
      return [
        Text(failureText(l, failure), key: const Key('places-failed')),
        const SizedBox(height: ZtSpacing.sm),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton(
            key: const Key('places-retry'),
            onPressed: () {
              setState(() {
                _searching = true;
                _failure = null;
              });
              _search(_query);
            },
            child: Text(l.tryAgain),
          ),
        ),
      ];
    }
    final results = _results ?? const <Place>[];
    if (results.isEmpty) {
      return [Text(l.searchNone, key: const Key('places-none'))];
    }
    return [
      _Heading(l.searchResults),
      for (final place in results)
        ListTile(
          key: Key('result-${place.id}'),
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            saved.contains(place.id)
                ? Icons.check_circle_outline
                : Icons.add_location_alt_outlined,
          ),
          title: Text(place.name),
          subtitle: place.whereabouts.isEmpty ? null : Text(place.whereabouts),
          onTap: () => _pick(place),
        ),
    ];
  }

  /// The places already picked.
  List<Widget> _saved(AppL10n l, SavedPlaces saved) {
    if (saved.places.isEmpty) {
      return [Text(l.noPlaces, key: const Key('places-empty'))];
    }
    final shown = saved.selected?.id;
    return [
      _Heading(l.yourPlaces),
      for (final place in saved.places)
        ListTile(
          key: Key('place-${place.id}'),
          contentPadding: EdgeInsets.zero,
          selected: place.id == shown,
          leading: Icon(place.id == shown ? Icons.place : Icons.place_outlined),
          title: Text(place.name),
          subtitle: switch ((place.id == shown, place.whereabouts)) {
            (true, '') => Text(l.placeShown),
            (true, final where) => Text('$where\n${l.placeShown}'),
            (false, '') => null,
            (false, final where) => Text(where),
          },
          trailing: IconButton(
            key: Key('place-remove-${place.id}'),
            tooltip: l.removePlace(place.name),
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _remove(saved, place),
          ),
          onTap: () => _show(place),
        ),
    ];
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: ZtSpacing.sm,
        bottom: ZtSpacing.xs,
      ),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}
