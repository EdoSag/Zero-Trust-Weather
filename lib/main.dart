import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import 'app/weather_config.dart';
import 'l10n/l10n.dart';
import 'ui/weather_home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // English or Hebrew, as picked in Settings, from the first frame.
  await ZtLanguageController.preload(null);
  runApp(
    ProviderScope(
      overrides: [
        ztAppConfigProvider.overrideWithValue(weatherAppConfig),
        // No account and no server of the suite's: the places stay on the
        // phone, and the forecast comes straight from the weather source.
        accountServiceProvider.overrideWithValue(
          AccountService(const NoAccountBackend()),
        ),
      ],
      child: const ZeroTrustWeatherApp(),
    ),
  );
}

class ZeroTrustWeatherApp extends ConsumerWidget {
  const ZeroTrustWeatherApp({super.key, this.home = const WeatherHome()});

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ZtThemeBuilder(
      builder: (context, theme, darkTheme, mode) => MaterialApp(
        // On-device task switcher label; the store name is Zero-Trust
        // Weather.
        title: 'ZT Weather',
        debugShowCheckedModeBanner: false,
        theme: theme,
        darkTheme: darkTheme,
        themeMode: mode,
        // English (default) or Hebrew, from Settings → Appearance → Language.
        locale: ref.watch(ztLanguageProvider),
        supportedLocales: ZtLanguages.supported,
        localizationsDelegates: const [
          AppL10n.delegate,
          ...ZtLanguages.delegates,
        ],
        home: home,
      ),
    );
  }
}
