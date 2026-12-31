import 'package:flutter/material.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import 'app/weather_config.dart';
import 'l10n/l10n.dart';
import 'ui/weather_home.dart';

// No account and no server of the suite's: the places stay on the phone,
// and the forecast comes straight from the weather source. The language
// picked in Settings loads before the first frame.
Future<void> main() =>
    ztRunApp(config: weatherAppConfig, app: const ZeroTrustWeatherApp());

class ZeroTrustWeatherApp extends StatelessWidget {
  const ZeroTrustWeatherApp({super.key, this.home = const WeatherHome()});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return ZtAppFrame(
      // On-device task switcher label; the store name is Zero-Trust
      // Weather.
      title: 'ZT Weather',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [AppL10n.delegate],
      // No account and nothing to lock.
      signInHandoff: false,
      autoLock: false,
      home: home,
    );
  }
}
