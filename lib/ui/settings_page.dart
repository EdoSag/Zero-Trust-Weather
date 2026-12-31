import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../app/providers.dart';
import '../app_info.dart';
import '../l10n/l10n.dart';
import '../weather/units.dart';
import 'sends_page.dart';

/// The suite's settings screen. Weather has no account, so it shows what
/// needs none (language, theme, About) and Weather's own rows: the units,
/// and the page that lists what the app sends.
class WeatherSettingsPage extends ConsumerWidget {
  const WeatherSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final units = ref.watch(unitsProvider);
    final set = ref.read(unitsProvider.notifier).set;
    return ZtSettingsPage(
      accountOptional: true,
      version: appVersion,
      onSignedOut: () => Navigator.of(context).popUntil((r) => r.isFirst),
      privacyPolicyUrl: Uri.parse('https://zerotrust.bz/privacy'),
      termsUrl: Uri.parse('https://zerotrust.bz/terms'),
      supportUrl: Uri.parse('https://zerotrust.bz/support'),
      // Weather's own rows, on the settings home under its name.
      groups: [
        ZtSettingsGroup(
          id: 'weather',
          icon: Icons.wb_sunny_outlined,
          title: ref.watch(ztAppConfigProvider).displayName,
          inline: true,
          rows: [
            _unitRow(
              _UnitTile<TemperatureUnit>(
                id: 'temperature',
                icon: Icons.thermostat,
                title: l.unitTemperature,
                value: units.temperature,
                names: {
                  TemperatureUnit.celsius: l.celsius,
                  TemperatureUnit.fahrenheit: l.fahrenheit,
                },
                onPicked: (v) => set(units.copyWith(temperature: v)),
              ),
            ),
            _unitRow(
              _UnitTile<WindUnit>(
                id: 'wind',
                icon: Icons.air,
                title: l.unitWind,
                value: units.wind,
                names: {
                  WindUnit.kmh: l.windKmh,
                  WindUnit.ms: l.windMs,
                  WindUnit.mph: l.windMph,
                  WindUnit.knots: l.windKnots,
                },
                onPicked: (v) => set(units.copyWith(wind: v)),
              ),
            ),
            _unitRow(
              _UnitTile<PrecipitationUnit>(
                id: 'precipitation',
                icon: Icons.umbrella_outlined,
                title: l.unitPrecipitation,
                value: units.precipitation,
                names: {
                  PrecipitationUnit.mm: l.precipitationMm,
                  PrecipitationUnit.inch: l.precipitationInch,
                },
                onPicked: (v) => set(units.copyWith(precipitation: v)),
              ),
            ),
            ZtSettingsRow.tile(
              ListTile(
                key: const Key('settings-sends'),
                leading: const Icon(Icons.fact_check_outlined),
                title: Text(l.whatSends),
                subtitle: Text(l.whatSendsHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const SendsPage()),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// A unit as a setting that search finds by its name.
ZtSettingsRow _unitRow<T extends Enum>(_UnitTile<T> tile) => ZtSettingsRow(
  title: tile.title,
  subtitle: tile.names[tile.value],
  child: tile,
);

/// One unit: its name and the choice in force. A tap opens the choices.
class _UnitTile<T extends Enum> extends StatelessWidget {
  const _UnitTile({
    required this.id,
    required this.icon,
    required this.title,
    required this.value,
    required this.names,
    required this.onPicked,
  });

  final String id;
  final IconData icon;
  final String title;
  final T value;
  final Map<T, String> names;
  final ValueChanged<T> onPicked;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('settings-unit-$id'),
    leading: Icon(icon),
    title: Text(title),
    subtitle: Text(names[value] ?? ''),
    onTap: () async {
      final picked = await showDialog<T>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(title),
          children: [
            for (final MapEntry(key: unit, value: name) in names.entries)
              SimpleDialogOption(
                key: Key('unit-${unit.name}'),
                onPressed: () => Navigator.of(context).pop(unit),
                child: Row(
                  children: [
                    Icon(
                      unit == value
                          ? Icons.radio_button_checked
                          : Icons.radio_button_unchecked,
                      color: unit == value
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                    const SizedBox(width: ZtSpacing.md),
                    Expanded(child: Text(name)),
                  ],
                ),
              ),
          ],
        ),
      );
      if (picked != null && picked != value) onPicked(picked);
    },
  );
}
