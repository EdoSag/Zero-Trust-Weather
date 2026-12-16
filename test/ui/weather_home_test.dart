import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_weather/ui/format.dart';
import 'package:zerotrust_weather/ui/places_page.dart';
import 'package:zerotrust_weather/ui/weather_home.dart';
import 'package:zerotrust_weather/weather/weather_source.dart';

import '../support/app.dart';

const unreachable = WeatherFailure(WeatherFailureKind.unreachable);

String textOf(WidgetTester tester, String name) =>
    tester.widget<Text>(key(name)).data!;

void main() {
  testWidgets('first start: says what it does, and asks nobody anything', (
    tester,
  ) async {
    window(tester, pixel);
    final source = FakeSource(Clock());
    await tester.pumpWidget(testApp(source));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    expect(find.text('Weather without your location'), findsOneWidget);
    expect(key('welcome-sends'), findsOneWidget);
    expect(key('home-refresh'), findsNothing);
    expect(source.asked, isEmpty);
    expect(source.searches, isEmpty);

    await tester.tap(key('welcome-add'));
    await tester.pumpAndSettle();
    expect(find.byType(PlacesPage), findsOneWidget);
    expect(source.searches, isEmpty);
  });

  testWidgets('the weather now, the coming hours and the coming days', (
    tester,
  ) async {
    window(tester, const Size(412, 3000));
    final source = FakeSource(Clock());
    await tester.pumpWidget(testApp(source, prefs: storeWith([telAviv])));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(source.asked, [telAviv]);

    expect(textOf(tester, 'home-title'), 'Tel Aviv');
    expect(textOf(tester, 'now-temperature'), ltr('18°'));
    expect(textOf(tester, 'now-sky'), 'Partly cloudy');
    expect(textOf(tester, 'now-feels'), 'Feels like ${ltr('17°')}');
    expect(
      textOf(tester, 'now-high-low'),
      'High ${ltr('20°')} · Low ${ltr('10°')}',
    );
    expect(key('home-updated'), findsOneWidget);
    expect(key('home-kept'), findsNothing);

    // The hours: this one first, then the place's own clock.
    expect(
      find.descendant(of: key('hour-0'), matching: find.text('Now')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: key('hour-1'), matching: find.text(ltr('1:00 PM'))),
      findsOneWidget,
    );
    // 15:00 is the rainy hour of the made-up forecast.
    expect(
      find.descendant(of: key('hour-3'), matching: find.text(ltr('60%'))),
      findsOneWidget,
    );
    expect(key('hour-23'), findsOneWidget);
    expect(key('hour-24'), findsNothing);

    // Today's details.
    Finder inDetail(String id, String text) =>
        find.descendant(of: key('detail-$id'), matching: find.text(text));
    expect(inDetail('wind', '14 km/h'), findsOneWidget);
    expect(inDetail('wind', 'From the north-west'), findsOneWidget);
    expect(inDetail('wind', 'Gusts up to 32 km/h'), findsOneWidget);
    expect(inDetail('humidity', ltr('56%')), findsOneWidget);
    expect(inDetail('precipitation', '0 mm'), findsOneWidget);
    expect(inDetail('uv', ltr('3')), findsOneWidget);
    expect(inDetail('sunrise', ltr('6:33 AM')), findsOneWidget);
    expect(inDetail('sunset', ltr('4:38 PM')), findsOneWidget);

    // Seven days, named.
    Finder inDay(int i, String text) =>
        find.descendant(of: key('day-$i'), matching: find.text(text));
    expect(inDay(0, 'Today'), findsOneWidget);
    expect(inDay(1, 'Tomorrow'), findsOneWidget);
    expect(inDay(2, 'Thursday'), findsOneWidget);
    expect(textOf(tester, 'day-2-sky'), 'Light rain · ${ltr('90%')}');
    // Rain that is unlikely is not mentioned.
    expect(textOf(tester, 'day-0-sky'), 'Clear sky');
    expect(textOf(tester, 'day-6-high'), ltr('26°'));
    expect(textOf(tester, 'day-6-low'), ltr('16°'));
    expect(key('day-7'), findsNothing);

    // The credit the data's licence asks for.
    expect(find.text('Weather data by Open-Meteo.com'), findsOneWidget);
  });

  testWidgets('in the units picked in Settings, converted on the phone', (
    tester,
  ) async {
    window(tester, const Size(412, 3000));
    final source = FakeSource(Clock());
    await tester.pumpWidget(
      testApp(
        source,
        prefs: storeWith([telAviv], units: 'fahrenheit,mph,inch'),
      ),
    );
    await tester.pumpAndSettle();
    expect(textOf(tester, 'now-temperature'), ltr('65°'));
    expect(find.text('9 mph'), findsOneWidget);
    expect(find.text('Gusts up to 20 mph'), findsOneWidget);
    expect(
      find.descendant(
        of: key('detail-precipitation'),
        matching: find.text('0 in'),
      ),
      findsOneWidget,
    );
    expect(source.asked, hasLength(1));
  });

  testWidgets('while it asks, it says so', (tester) async {
    window(tester, pixel);
    final source = FakeSource(Clock())..gate = Completer<void>();
    await tester.pumpWidget(testApp(source, prefs: storeWith([telAviv])));
    await tester.pump();
    await tester.pump();
    expect(key('home-loading'), findsOneWidget);
    expect(find.text('Getting the forecast…'), findsOneWidget);
    source.gate!.complete();
    await tester.pumpAndSettle();
    expect(key('home-loading'), findsNothing);
    expect(key('home-now'), findsOneWidget);
  });

  testWidgets('no connection and nothing kept: says so, and tries on a tap', (
    tester,
  ) async {
    window(tester, pixel);
    final source = FakeSource(Clock())..failure = unreachable;
    await tester.pumpWidget(testApp(source, prefs: storeWith([telAviv])));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(key('home-failed'), findsOneWidget);
    expect(
      find.textContaining("Couldn't reach the weather service"),
      findsOneWidget,
    );
    expect(source.asked, hasLength(1));

    // Nothing tries again by itself.
    await tester.pump(const Duration(minutes: 5));
    expect(source.asked, hasLength(1));

    source.failure = null;
    await tester.tap(key('home-retry'));
    await tester.pumpAndSettle();
    expect(source.asked, hasLength(2));
    expect(key('home-now'), findsOneWidget);
  });

  testWidgets('no connection, but a forecast kept: shows it and says how old', (
    tester,
  ) async {
    window(tester, const Size(412, 3000));
    final old = forecastAt(noon.subtract(const Duration(hours: 3)));
    final source = FakeSource(Clock())..failure = unreachable;
    await tester.pumpWidget(
      testApp(source, prefs: storeWith([telAviv], kept: {telAviv: old})),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(key('home-kept'), findsOneWidget);
    expect(
      find.textContaining('No connection to the weather service'),
      findsOneWidget,
    );
    expect(key('home-updated'), findsNothing);
    // Three hours on, "now" is the kept forecast's hour for noon: 12:00
    // of the made-up forecast is 13.1 + 12 × 0.5 = 19.1°.
    expect(textOf(tester, 'now-temperature'), ltr('19°'));
    expect(textOf(tester, 'now-sky'), 'Overcast');
  });

  testWidgets('a forecast kept too long has no "now" left', (tester) async {
    window(tester, const Size(412, 3000));
    final old = forecastAt(noon.subtract(const Duration(days: 4)));
    final source = FakeSource(Clock())..failure = unreachable;
    await tester.pumpWidget(
      testApp(source, prefs: storeWith([telAviv], kept: {telAviv: old})),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(key('home-now-gone'), findsOneWidget);
    expect(key('home-now'), findsNothing);
    expect(key('home-hours'), findsNothing);
    // The days still known are shown.
    expect(key('day-0'), findsOneWidget);
  });

  testWidgets('the refresh button asks again', (tester) async {
    window(tester, pixel);
    final source = FakeSource(Clock());
    await tester.pumpWidget(testApp(source, prefs: storeWith([telAviv])));
    await tester.pumpAndSettle();
    source.temperature = 23.2;
    await tester.tap(key('home-refresh'));
    await tester.pumpAndSettle();
    expect(source.asked, hasLength(2));
    expect(textOf(tester, 'now-temperature'), ltr('23°'));
  });

  testWidgets('coming back to the app asks only when the forecast is old', (
    tester,
  ) async {
    window(tester, pixel);
    final clock = Clock();
    final source = FakeSource(clock);
    await tester.pumpWidget(testApp(source, prefs: storeWith([telAviv])));
    await tester.pumpAndSettle();

    clock.pass(const Duration(minutes: 5));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(source.asked, hasLength(1));

    clock.pass(const Duration(minutes: 40));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pumpAndSettle();
    // In the background: nothing.
    expect(source.asked, hasLength(1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(source.asked, hasLength(2));
  });

  testWidgets(
    'left open, the screen moves on with the clock and asks nothing',
    (tester) async {
      window(tester, const Size(412, 3000));
      final clock = Clock();
      final source = FakeSource(clock);
      await tester.pumpWidget(testApp(source, prefs: storeWith([telAviv])));
      await tester.pumpAndSettle();
      expect(textOf(tester, 'now-temperature'), ltr('18°'));
      expect(
        find.descendant(of: key('hour-1'), matching: find.text(ltr('1:00 PM'))),
        findsOneWidget,
      );

      // 80 minutes on it is 13:40: the hours start an hour later, and "now"
      // is the forecast's own 13:00, 13.1 + 13 × 0.5 = 19.6°.
      clock.pass(const Duration(minutes: 80));
      await tester.pump(WeatherHome.redrawEvery);
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(of: key('hour-1'), matching: find.text(ltr('2:00 PM'))),
        findsOneWidget,
      );
      expect(textOf(tester, 'now-temperature'), ltr('20°'));
      // Drawn again from what the phone holds; the source heard nothing.
      expect(source.asked, hasLength(1));
    },
  );

  testWidgets('coming back with a new forecast still moves on with the clock', (
    tester,
  ) async {
    window(tester, const Size(412, 3000));
    // 12:50 in Israel.
    final clock = Clock(noon.add(const Duration(minutes: 30)));
    final source = FakeSource(clock);
    await tester.pumpWidget(testApp(source, prefs: storeWith([telAviv])));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: key('hour-1'), matching: find.text(ltr('1:00 PM'))),
      findsOneWidget,
    );

    // Away for 15 minutes, across 13:00. The forecast is still new.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.pass(const Duration(minutes: 15));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(source.asked, hasLength(1));
    expect(
      find.descendant(of: key('hour-1'), matching: find.text(ltr('2:00 PM'))),
      findsOneWidget,
    );
  });

  for (final brightness in Brightness.values) {
    testWidgets('Hebrew on a small phone with large text, ${brightness.name}', (
      tester,
    ) async {
      window(tester, smallPhone);
      final source = FakeSource(Clock());
      await tester.pumpWidget(
        testApp(
          source,
          prefs: storeWith([telAviv]),
          locale: hebrew,
          textScale: 1.3,
          brightness: brightness,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(textOf(tester, 'now-sky'), 'מעונן חלקית');
      // A minus sign stays in front of its number in a right-to-left line.
      expect(ltr('-3°'), '\u2066-3°\u2069');

      for (final name in [
        'detail-wind',
        'detail-sunset',
        'day-0',
        'day-6',
        'home-credit',
      ]) {
        await scrollTo(tester, key(name));
        expectInsideWindow(tester, key(name));
        expect(tester.takeException(), isNull, reason: name);
        if (name == 'day-0') {
          expect(
            find.descendant(of: key(name), matching: find.text('היום')),
            findsOneWidget,
          );
        }
      }
    });
  }

  testWidgets('Hebrew welcome on a small phone with large text', (
    tester,
  ) async {
    window(tester, smallPhone);
    await tester.pumpWidget(
      testApp(FakeSource(Clock()), locale: hebrew, textScale: 1.3),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('מזג אוויר בלי המיקום שלך'), findsOneWidget);
    await scrollTo(tester, key('welcome-add'));
    expectInsideWindow(tester, key('welcome-add'));
  });
}
