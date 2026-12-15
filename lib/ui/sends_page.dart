import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../app/providers.dart';
import '../l10n/l10n.dart';

/// Everything that leaves the phone, in plain words, and what stays on it.
class SendsPage extends ConsumerWidget {
  const SendsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final source = ref.watch(weatherSourceProvider);
    Widget part(String id, String title, String body) => Padding(
      key: Key('sends-$id'),
      padding: const EdgeInsets.only(top: ZtSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleMedium),
          ),
          const SizedBox(height: ZtSpacing.xs),
          Text(body),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.whatSends)),
      body: ZtReadableListView(
        maxWidth: ZtLayout.formWidth,
        padding: const EdgeInsets.all(ZtSpacing.md),
        children: [
          Text(l.sendsIntro, key: const Key('sends-intro')),
          part('forecast', l.sendsForecastTitle, l.sendsForecast(source.name)),
          part('search', l.sendsSearchTitle, l.sendsSearch(source.name)),
          part('address', l.sendsAddressTitle, l.sendsAddress(source.name)),
          part('stays', l.sendsStaysTitle, l.sendsStays),
          const SizedBox(height: ZtSpacing.lg),
          Text(l.sendsUpdates, key: const Key('sends-updates')),
          const SizedBox(height: ZtSpacing.lg),
          Text(
            l.sendsCredit(source.name),
            key: const Key('sends-credit'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              key: const Key('sends-source'),
              onPressed: () => launchUrl(
                source.website,
                mode: LaunchMode.externalApplication,
              ),
              child: Text(source.website.host),
            ),
          ),
        ],
      ),
    );
  }
}
