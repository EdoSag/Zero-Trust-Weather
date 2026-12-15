import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../app/providers.dart';
import '../app/weather_config.dart';
import '../l10n/l10n.dart';
import '../weather/conditions.dart';
import '../weather/models.dart';
import '../weather/units.dart';
import '../weather/weather_source.dart';
import 'format.dart';
import 'places_page.dart';
import 'settings_page.dart';

/// The app's home: the weather at the chosen place now, the coming hours
/// and the coming days.
class WeatherHome extends ConsumerStatefulWidget {
  const WeatherHome({super.key});

  /// How often the open screen is drawn again from the clock.
  static const Duration redrawEvery = Duration(minutes: 1);

  @override
  ConsumerState<WeatherHome> createState() => _WeatherHomeState();
}

class _WeatherHomeState extends ConsumerState<WeatherHome>
    with WidgetsBindingObserver {
  bool _refreshing = false;
  Timer? _minute;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startMinutes();
  }

  @override
  void dispose() {
    _minute?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Once a minute, with the app on screen, what is shown is drawn again
  /// from the forecast already here, so an hour or a day that has passed
  /// moves on. Nothing is asked of the source for it.
  void _startMinutes() {
    _minute?.cancel();
    _minute = Timer.periodic(WeatherHome.redrawEvery, (_) {
      if (mounted) ref.read(clockTickProvider.notifier).tick();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back in front: a forecast that has grown old is asked for again.
    // This is the only thing that asks without a tap, and it happens only
    // with the app on screen.
    if (state == AppLifecycleState.resumed) {
      // Time went on while the app was away, so draw from the clock again
      // first; a forecast that is still new asks for nothing below.
      ref.read(clockTickProvider.notifier).tick();
      _startMinutes();
      ref.read(weatherProvider.notifier).refreshIfStale();
    } else if (state == AppLifecycleState.paused) {
      // Out of sight: nothing to redraw, so no timer runs.
      _minute?.cancel();
      _minute = null;
    }
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    setState(() => _refreshing = true);
    try {
      await ref.read(weatherProvider.notifier).refresh();
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  void _openPlaces() => Navigator.of(
    context,
  ).push<void>(MaterialPageRoute(builder: (_) => const PlacesPage()));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final weather = ref.watch(weatherProvider);
    final place = ref.watch(placesProvider).value?.selected;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          place?.name ?? l.appTitle,
          key: const Key('home-title'),
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (place != null)
            IconButton(
              key: const Key('home-refresh'),
              tooltip: l.refreshTooltip,
              onPressed: _refreshing || weather.isLoading ? null : _refresh,
              icon: const Icon(Icons.refresh),
            ),
          IconButton(
            key: const Key('home-places'),
            tooltip: l.placesTooltip,
            icon: const Icon(Icons.place_outlined),
            onPressed: _openPlaces,
          ),
          IconButton(
            key: const Key('home-settings'),
            tooltip: l.settingsTooltip,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const WeatherSettingsPage()),
            ),
          ),
        ],
        bottom: _refreshing
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(key: Key('home-refreshing')),
              )
            : null,
      ),
      body: switch (weather) {
        AsyncData(:final value?) => RefreshIndicator(
          onRefresh: _refresh,
          child: _Weather(view: value),
        ),
        AsyncData() => _Welcome(onAdd: _openPlaces),
        AsyncError(:final error) when !weather.isLoading => _Failed(
          error: error,
          onRetry: _refresh,
        ),
        _ => const _Loading(),
      },
    );
  }
}

/// Before the first place is picked.
class _Welcome extends StatelessWidget {
  const _Welcome({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return ZtReadableListView(
      maxWidth: ZtLayout.formWidth,
      padding: const EdgeInsets.all(ZtSpacing.lg),
      children: [
        const SizedBox(height: ZtSpacing.lg),
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: ZtBrandMark(app: weatherSuiteApp, size: 72),
        ),
        const SizedBox(height: ZtSpacing.lg),
        Text(
          l.welcomeTitle,
          key: const Key('welcome-title'),
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: ZtSpacing.md),
        Text(l.welcomeBody),
        const SizedBox(height: ZtSpacing.lg),
        FilledButton.icon(
          key: const Key('welcome-add'),
          onPressed: onAdd,
          icon: const Icon(Icons.add_location_alt_outlined),
          label: Text(l.addPlace),
        ),
        const SizedBox(height: ZtSpacing.md),
        Text(
          l.welcomeSends,
          key: const Key('welcome-sends'),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => Center(
    key: const Key('home-loading'),
    child: Padding(
      padding: const EdgeInsets.all(ZtSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: ZtSpacing.md),
          Text(context.l10n.loading, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

/// No forecast, new or kept.
class _Failed extends StatelessWidget {
  const _Failed({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final failure = error is WeatherFailure
        ? error as WeatherFailure
        : const WeatherFailure(WeatherFailureKind.badAnswer);
    return ZtReadableListView(
      key: const Key('home-failed'),
      maxWidth: ZtLayout.formWidth,
      padding: const EdgeInsets.all(ZtSpacing.lg),
      children: [
        const SizedBox(height: ZtSpacing.lg),
        Icon(
          Icons.cloud_off_outlined,
          size: 48,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(height: ZtSpacing.md),
        Text(failureText(l, failure), textAlign: TextAlign.center),
        const SizedBox(height: ZtSpacing.md),
        Center(
          child: FilledButton(
            key: const Key('home-retry'),
            onPressed: onRetry,
            child: Text(l.tryAgain),
          ),
        ),
      ],
    );
  }
}

class _Weather extends ConsumerWidget {
  const _Weather({required this.view});

  final WeatherView view;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final units = ref.watch(unitsProvider);
    // The clock does not say when it has moved; the minute count does.
    ref.watch(clockTickProvider);
    final now = ref.watch(nowProvider)();
    final forecast = view.forecast;
    final current = forecast.nowAt(now);
    final hours = forecast.hoursFrom(now);
    final days = forecast.daysFrom(now);
    final today = days.firstOrNull;
    final source = ref.watch(weatherSourceProvider);
    final when = _fetchedText(context, forecast.fetchedAt, now);
    final dim = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ZtReadableListView(
      key: const Key('home-weather'),
      padding: const EdgeInsets.all(ZtSpacing.md),
      children: [
        if (view.failure case final failure?)
          _Kept(
            text: switch (failure.kind) {
              WeatherFailureKind.unreachable => l.keptUnreachable(when),
              WeatherFailureKind.busy => l.keptBusy(when),
              WeatherFailureKind.badAnswer => l.keptBadAnswer(when),
            },
          ),
        if (current != null)
          _Now(current: current, today: today, units: units)
        else
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ZtSpacing.md),
            child: Text(l.nowGone, key: const Key('home-now-gone')),
          ),
        if (view.failure == null)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: ZtSpacing.sm),
            child: Text(
              l.updatedAt(when),
              key: const Key('home-updated'),
              style: dim,
            ),
          ),
        if (hours.isNotEmpty) ...[
          _SectionTitle(l.sectionHours),
          _Hours(hours: hours, units: units),
        ],
        if (current != null || today != null) ...[
          _SectionTitle(l.sectionDetails),
          _Details(current: current, today: today, units: units),
        ],
        if (days.isNotEmpty) ...[
          _SectionTitle(l.sectionDays),
          for (final (i, day) in days.indexed)
            _DayRow(day: day, index: i, units: units),
        ],
        const SizedBox(height: ZtSpacing.md),
        // The credit the source's licence (CC BY 4.0) asks for.
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            key: const Key('home-credit'),
            onPressed: () =>
                launchUrl(source.website, mode: LaunchMode.externalApplication),
            child: Text(l.dataBy(source.name)),
          ),
        ),
      ],
    );
  }

  /// "14:32" for today, "Dec 14, 14:32" for an older one. In the phone's
  /// own time: it is about when this phone asked.
  static String _fetchedText(
    BuildContext context,
    DateTime fetchedAt,
    DateTime now,
  ) {
    final at = fetchedAt.toLocal();
    final here = now.toLocal();
    final time = clockText(context, at);
    final sameDay =
        at.year == here.year && at.month == here.month && at.day == here.day;
    if (sameDay) return time;
    return context.l10n.dayAndTime(shortDateText(context, at), time);
  }
}

/// The note above a forecast that is a kept one.
class _Kept extends StatelessWidget {
  const _Kept({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: const Key('home-kept'),
      margin: const EdgeInsets.only(bottom: ZtSpacing.md),
      color: scheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(ZtSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.cloud_off_outlined, color: scheme.onSecondaryContainer),
            const SizedBox(width: ZtSpacing.md),
            Expanded(
              child: Text(
                text,
                style: TextStyle(color: scheme.onSecondaryContainer),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        top: ZtSpacing.lg,
        bottom: ZtSpacing.sm,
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

/// The weather right now, large.
class _Now extends StatelessWidget {
  const _Now({required this.current, required this.today, required this.units});

  final Conditions current;
  final DayForecast? today;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final kind = WeatherKind.fromCode(current.code);
    final sky = skyText(l, current.code);
    return Row(
      key: const Key('home-now'),
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(
          kind.icon(isDay: current.isDay),
          size: 64,
          color: theme.colorScheme.secondary,
          semanticLabel: sky,
        ),
        const SizedBox(width: ZtSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                temperatureText(current.temperature, units),
                key: const Key('now-temperature'),
                style: theme.textTheme.displayMedium,
              ),
              Text(
                sky,
                key: const Key('now-sky'),
                style: theme.textTheme.titleMedium,
              ),
              if (current.feelsLike != null)
                Text(
                  l.feelsLike(temperatureText(current.feelsLike, units)),
                  key: const Key('now-feels'),
                ),
              if (today != null && (today!.high != null || today!.low != null))
                Text(
                  l.highLow(
                    temperatureText(today!.high, units),
                    temperatureText(today!.low, units),
                  ),
                  key: const Key('now-high-low'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The coming hours, side by side. Scrolls sideways.
class _Hours extends StatelessWidget {
  const _Hours({required this.hours, required this.units});

  final List<Conditions> hours;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final dim = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return SingleChildScrollView(
      key: const Key('home-hours'),
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, hour) in hours.indexed)
            Padding(
              key: Key('hour-$i'),
              padding: const EdgeInsetsDirectional.only(end: ZtSpacing.md),
              child: MergeSemantics(
                child: Column(
                  children: [
                    Text(
                      i == 0 ? l.now : clockText(context, hour.time),
                      style: dim,
                    ),
                    const SizedBox(height: ZtSpacing.xs),
                    Icon(
                      WeatherKind.fromCode(hour.code).icon(isDay: hour.isDay),
                      color: theme.colorScheme.secondary,
                      semanticLabel: skyText(l, hour.code),
                    ),
                    const SizedBox(height: ZtSpacing.xs),
                    Text(
                      temperatureText(hour.temperature, units),
                      style: theme.textTheme.titleSmall,
                    ),
                    // Only when rain or snow is at all likely, so that a
                    // dry day reads clean.
                    Text(
                      (hour.precipitationChance ?? 0) >= 10
                          ? percentText(hour.precipitationChance)
                          : '',
                      style: dim,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Wind, humidity, rain, UV and the sun's times, two to a row.
class _Details extends StatelessWidget {
  const _Details({
    required this.current,
    required this.today,
    required this.units,
  });

  final Conditions? current;
  final DayForecast? today;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = current;
    final d = today;
    final gusts = c?.windGusts;
    final items = [
      if (c != null)
        _Detail(
          id: 'wind',
          icon: Icons.air,
          label: l.wind,
          value: windText(l, c.windSpeed, units),
          notes: [
            ?windFromText(l, c.windDirection),
            if (gusts != null) l.gusts(windText(l, gusts, units)),
          ],
        ),
      if (c != null)
        _Detail(
          id: 'humidity',
          icon: Icons.water_drop_outlined,
          label: l.humidity,
          value: percentText(c.humidity),
        ),
      if (d != null)
        _Detail(
          id: 'precipitation',
          icon: Icons.umbrella_outlined,
          label: l.precipitation,
          value: precipitationText(l, d.precipitation, units),
          notes: [
            if (d.precipitationChance != null)
              l.chanceOf(percentText(d.precipitationChance)),
          ],
        ),
      if (d != null)
        _Detail(
          id: 'uv',
          icon: Icons.light_mode_outlined,
          label: l.uvIndex,
          value: d.uvMax == null ? noValue : ltr('${d.uvMax!.round()}'),
        ),
      if (d != null)
        _Detail(
          id: 'sunrise',
          icon: Icons.wb_twilight,
          label: l.sunrise,
          value: clockText(context, d.sunrise),
        ),
      if (d != null)
        _Detail(
          id: 'sunset',
          icon: Icons.nightlight_outlined,
          label: l.sunset,
          value: clockText(context, d.sunset),
        ),
    ];
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = ZtSpacing.sm;
        // Two to a row; one to a row where two would be cramped (a small
        // phone with large text).
        final scaled = MediaQuery.textScalerOf(context).scale(14) / 14;
        final two = constraints.maxWidth / scaled >= 300;
        final width = two
            ? (constraints.maxWidth - gap) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final item in items) SizedBox(width: width, child: item),
          ],
        );
      },
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({
    required this.id,
    required this.icon,
    required this.label,
    required this.value,
    this.notes = const [],
  });

  final String id;
  final IconData icon;
  final String label;
  final String value;
  final List<String> notes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dim = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      key: Key('detail-$id'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(ZtSpacing.md),
        child: MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ExcludeSemantics(
                    child: Icon(
                      icon,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: ZtSpacing.sm),
                  Expanded(child: Text(label, style: dim)),
                ],
              ),
              const SizedBox(height: ZtSpacing.xs),
              Text(value, style: theme.textTheme.titleMedium),
              for (final note in notes) Text(note, style: dim),
            ],
          ),
        ),
      ),
    );
  }
}

/// One day: its name, the sky with the chance of rain, and the high and
/// the low.
class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.index, required this.units});

  final DayForecast day;
  final int index;
  final Units units;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final dim = theme.colorScheme.onSurfaceVariant;
    final sky = skyText(l, day.code);
    final name = switch (index) {
      0 => l.today,
      1 => l.tomorrow,
      _ => weekdayText(context, day.date),
    };
    final high = temperatureText(day.high, units);
    final low = temperatureText(day.low, units);
    return MergeSemantics(
      child: Padding(
        key: Key('day-$index'),
        padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.bodyLarge),
                  Text(
                    // Only when rain or snow is at all likely.
                    (day.precipitationChance ?? 0) >= 10
                        ? l.skyAndChance(
                            sky,
                            percentText(day.precipitationChance),
                          )
                        : sky,
                    key: Key('day-$index-sky'),
                    style: theme.textTheme.bodySmall?.copyWith(color: dim),
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZtSpacing.sm),
            ExcludeSemantics(
              child: Icon(
                WeatherKind.fromCode(day.code).icon(),
                color: theme.colorScheme.secondary,
              ),
            ),
            const SizedBox(width: ZtSpacing.sm),
            // The high, then the low. Side by side where there is room,
            // one above the other on a narrow screen with large text.
            Flexible(
              flex: 2,
              child: Semantics(
                label: l.highLow(high, low),
                child: ExcludeSemantics(
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: ZtSpacing.sm,
                    children: [
                      Text(
                        high,
                        key: Key('day-$index-high'),
                        style: theme.textTheme.titleSmall,
                      ),
                      Text(
                        low,
                        key: Key('day-$index-low'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: dim,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
