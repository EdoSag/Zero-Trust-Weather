import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_weather/app/providers.dart';
import 'package:zerotrust_weather/app_info.dart';
import 'package:zerotrust_weather/ui/format.dart';
import 'package:zerotrust_weather/ui/sends_page.dart';
import 'package:zerotrust_weather/ui/settings_page.dart';

import '../support/app.dart';

void main() {
  testWidgets('settings: no account, Weather\'s rows, in order', (
    tester,
  ) async {
    window(tester, const Size(412, 3000));
    await tester.pumpWidget(
      testApp(FakeSource(Clock()), home: const WeatherSettingsPage()),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Weather has no account: nothing offers one.
    expect(find.text('Sign in or create an account'), findsNothing);
    expect(find.text('Account'), findsNothing);
    expect(find.text('Sign out'), findsNothing);

    var last = tester.getRect(find.text('Zero-Trust Weather').first);
    for (final name in [
      'settings-unit-temperature',
      'settings-unit-wind',
      'settings-unit-precipitation',
      'settings-sends',
    ]) {
      final rect = tester.getRect(key(name));
      expect(rect.top, greaterThanOrEqualTo(last.bottom - 0.5), reason: name);
      expectInsideWindow(tester, key(name));
      last = rect;
    }
    expect(find.text('Celsius (°C)'), findsOneWidget);
    expect(find.text('Kilometres per hour'), findsOneWidget);
    expect(find.text('Millimetres'), findsOneWidget);
    // The suite's own groups are there too, with the app's version on
    // About; the language sits in its group.
    expect(find.textContaining('Version $appVersion'), findsOneWidget);
    await tester.tap(find.text('Appearance and language'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
  });

  testWidgets(
    'a unit picked in Settings is kept, and shows on the home screen',
    (tester) async {
      window(tester, const Size(412, 3000));
      final source = FakeSource(Clock());
      final prefs = storeWith([telAviv]);
      await tester.pumpWidget(testApp(source, prefs: prefs));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(key('now-temperature')).data, ltr('18°'));

      await tester.tap(key('home-settings'));
      await tester.pumpAndSettle();
      await tester.tap(key('settings-unit-temperature'));
      await tester.pumpAndSettle();
      expect(key('unit-celsius'), findsOneWidget);
      await tester.tap(key('unit-fahrenheit'));
      await tester.pumpAndSettle();
      expect(find.text('Fahrenheit (°F)'), findsOneWidget);
      expect(prefs.values[UnitsController.key], 'fahrenheit,kmh,mm');

      await tester.tap(key('settings-unit-wind'));
      await tester.pumpAndSettle();
      await tester.tap(key('unit-knots'));
      await tester.pumpAndSettle();
      expect(prefs.values[UnitsController.key], 'fahrenheit,knots,mm');

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(key('now-temperature')).data, ltr('65°'));
      expect(find.text('8 kn'), findsOneWidget);
      // Converted on the phone: the source was not asked again.
      expect(source.asked, hasLength(1));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('closing the choice without picking changes nothing', (
    tester,
  ) async {
    window(tester, const Size(412, 3000));
    final prefs = storeWith(const []);
    await tester.pumpWidget(
      testApp(
        FakeSource(Clock()),
        home: const WeatherSettingsPage(),
        prefs: prefs,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(key('settings-unit-precipitation'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(prefs.values[UnitsController.key], isNull);
    expect(find.text('Millimetres'), findsOneWidget);
  });

  testWidgets('settings in Hebrew on a small phone with large text', (
    tester,
  ) async {
    window(tester, smallPhone);
    await tester.pumpWidget(
      testApp(
        FakeSource(Clock()),
        home: const WeatherSettingsPage(),
        locale: hebrew,
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();
    await scrollTo(tester, key('settings-unit-wind'));
    expectInsideWindow(tester, key('settings-unit-wind'));
    await tester.tap(key('settings-unit-wind'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expectInsideWindow(tester, key('unit-knots'));
    await tester.tap(key('unit-kmh'));
    await tester.pumpAndSettle();

    await scrollTo(tester, key('settings-sends'));
    expectInsideWindow(tester, key('settings-sends'));
    expect(tester.takeException(), isNull);
  });

  group('What ZT Weather sends', () {
    testWidgets('opens from settings and lists everything, in order', (
      tester,
    ) async {
      window(tester, const Size(412, 3000));
      final source = FakeSource(Clock());
      await tester.pumpWidget(
        testApp(source, home: const WeatherSettingsPage()),
      );
      await tester.pumpAndSettle();
      await tester.tap(key('settings-sends'));
      await tester.pumpAndSettle();
      expect(find.byType(SendsPage), findsOneWidget);
      expect(tester.takeException(), isNull);

      var last = tester.getRect(key('sends-intro'));
      for (final part in [
        'forecast',
        'search',
        'address',
        'stays',
        'updates',
        'credit',
        'source',
      ]) {
        final rect = tester.getRect(key('sends-$part'));
        expect(rect.top, greaterThanOrEqualTo(last.bottom - 0.5), reason: part);
        last = rect;
      }
      // The source is named, and so is what it can see.
      expect(find.textContaining('Open-Meteo.com'), findsWidgets);
      expect(find.textContaining('internet address'), findsWidgets);
      expect(find.textContaining('CC BY 4.0'), findsOneWidget);
      expect(find.text('open-meteo.com'), findsOneWidget);
      // Reading the page asks the source nothing.
      expect(source.asked, isEmpty);
      expect(source.searches, isEmpty);
    });

    testWidgets('in Hebrew on a small phone with large text', (tester) async {
      window(tester, smallPhone);
      await tester.pumpWidget(
        testApp(
          FakeSource(Clock()),
          home: const SendsPage(),
          locale: hebrew,
          textScale: 1.3,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await scrollTo(tester, key('sends-source'));
      expectInsideWindow(tester, key('sends-credit'));
      expect(tester.takeException(), isNull);
    });
  });
}
