import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_weather/app/providers.dart';
import 'package:zerotrust_weather/ui/places_page.dart';
import 'package:zerotrust_weather/weather/weather_source.dart';

import '../support/app.dart';

/// Past the pause between typing and asking.
const rested = Duration(milliseconds: 500);

void main() {
  testWidgets('search, pick, and the forecast is on the home screen', (
    tester,
  ) async {
    window(tester, pixel);
    final source = FakeSource(Clock());
    final prefs = storeWith(const []);
    await tester.pumpWidget(testApp(source, prefs: prefs));
    await tester.pumpAndSettle();
    await tester.tap(key('welcome-add'));
    await tester.pumpAndSettle();

    expect(key('places-note'), findsOneWidget);
    expect(key('places-empty'), findsOneWidget);

    await tester.enterText(key('places-search'), 'Tel');
    await tester.pump();
    // Not yet: the typing may go on.
    expect(source.searches, isEmpty);
    await tester.pump(rested);
    await tester.pumpAndSettle();
    expect(source.searches, [('Tel', 'en')]);

    expect(find.text('Tel Aviv'), findsOneWidget);
    expect(find.text('Tel Aviv District, Israel'), findsOneWidget);
    await tester.tap(key('result-${telAviv.id}'));
    await tester.pumpAndSettle();

    expect(find.byType(PlacesPage), findsNothing);
    expect(tester.widget<Text>(key('home-title')).data, 'Tel Aviv');
    expect(key('home-now'), findsOneWidget);
    expect(source.asked, [telAviv]);
    expect(SavedPlaces.decode(prefs.values[PlacesController.key]).places, [
      telAviv,
    ]);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a name typed letter by letter is one request', (tester) async {
    window(tester, pixel);
    final source = FakeSource(Clock());
    await tester.pumpWidget(testApp(source, home: const PlacesPage()));
    await tester.pumpAndSettle();
    for (final text in ['T', 'Ti', 'Tib', 'Tibe']) {
      await tester.enterText(key('places-search'), text);
      await tester.pump(const Duration(milliseconds: 150));
    }
    await tester.pump(rested);
    await tester.pumpAndSettle();
    expect(source.searches, [('Tibe', 'en')]);
  });

  testWidgets('one letter is not sent', (tester) async {
    window(tester, pixel);
    final source = FakeSource(Clock());
    await tester.pumpWidget(testApp(source, home: const PlacesPage()));
    await tester.pumpAndSettle();
    await tester.enterText(key('places-search'), 'T');
    await tester.pump(rested);
    await tester.pumpAndSettle();
    expect(key('places-min'), findsOneWidget);
    expect(source.searches, isEmpty);
  });

  testWidgets('the search goes out in the language of the app', (tester) async {
    window(tester, pixel);
    final source = FakeSource(Clock());
    await tester.pumpWidget(
      testApp(source, home: const PlacesPage(), locale: hebrew),
    );
    await tester.pumpAndSettle();
    await tester.enterText(key('places-search'), 'טבריה');
    await tester.pump(rested);
    await tester.pumpAndSettle();
    expect(source.searches, [('טבריה', 'he')]);
  });

  testWidgets('nothing by that name', (tester) async {
    window(tester, pixel);
    final source = FakeSource(Clock())..results = [];
    await tester.pumpWidget(testApp(source, home: const PlacesPage()));
    await tester.pumpAndSettle();
    await tester.enterText(key('places-search'), 'Qqqq');
    await tester.pump(rested);
    await tester.pumpAndSettle();
    expect(find.text('No place by that name.'), findsOneWidget);
  });

  testWidgets('an answer to an older search is dropped', (tester) async {
    window(tester, pixel);
    final source = FakeSource(Clock())..gate = Completer<void>();
    await tester.pumpWidget(testApp(source, home: const PlacesPage()));
    await tester.pumpAndSettle();
    await tester.enterText(key('places-search'), 'Tel');
    await tester.pump(rested);
    expect(source.searches, hasLength(1));
    expect(key('places-searching'), findsOneWidget);

    // The user clears the field before the answer is in.
    await tester.tap(key('places-search-clear'));
    await tester.pump();
    source.gate!.complete();
    await tester.pumpAndSettle();
    expect(key('result-${telAviv.id}'), findsNothing);
    expect(key('places-empty'), findsOneWidget);
  });

  testWidgets('a failed search says so and tries again on a tap', (
    tester,
  ) async {
    window(tester, pixel);
    final source = FakeSource(Clock())
      ..failure = const WeatherFailure(WeatherFailureKind.unreachable);
    await tester.pumpWidget(testApp(source, home: const PlacesPage()));
    await tester.pumpAndSettle();
    await tester.enterText(key('places-search'), 'Tel');
    await tester.pump(rested);
    await tester.pumpAndSettle();
    expect(key('places-failed'), findsOneWidget);
    expect(source.searches, hasLength(1));

    source.failure = null;
    await tester.tap(key('places-retry'));
    await tester.pumpAndSettle();
    expect(source.searches, hasLength(2));
    expect(key('result-${telAviv.id}'), findsOneWidget);
  });

  testWidgets('pick another saved place', (tester) async {
    window(tester, pixel);
    final source = FakeSource(Clock());
    await tester.pumpWidget(
      testApp(source, prefs: storeWith([telAviv, tiberias])),
    );
    await tester.pumpAndSettle();
    await tester.tap(key('home-places'));
    await tester.pumpAndSettle();
    expect(find.text('Your places'), findsOneWidget);
    expect(find.textContaining('On the home screen'), findsOneWidget);

    await tester.tap(key('place-${tiberias.id}'));
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(key('home-title')).data, 'Tiberias');
    expect(source.asked, [telAviv, tiberias]);
  });

  testWidgets('remove a place, and undo', (tester) async {
    window(tester, pixel);
    final source = FakeSource(Clock());
    final prefs = storeWith([telAviv, tiberias]);
    await tester.pumpWidget(
      testApp(source, home: const PlacesPage(), prefs: prefs),
    );
    await tester.pumpAndSettle();

    await tester.tap(key('place-remove-${telAviv.id}'));
    await tester.pumpAndSettle();
    expect(key('place-${telAviv.id}'), findsNothing);
    expect(find.text('Tel Aviv was removed'), findsOneWidget);
    expect(SavedPlaces.decode(prefs.values[PlacesController.key]).places, [
      tiberias,
    ]);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final saved = SavedPlaces.decode(prefs.values[PlacesController.key]);
    expect(saved.places, [telAviv, tiberias]);
    expect(saved.selected, telAviv);
    expect(key('place-${telAviv.id}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Hebrew on a small phone with large text', (tester) async {
    window(tester, smallPhone);
    final source = FakeSource(Clock());
    await tester.pumpWidget(
      testApp(
        source,
        home: const PlacesPage(),
        prefs: storeWith([telAviv, tiberias]),
        locale: hebrew,
        textScale: 1.3,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expectInsideWindow(tester, key('places-search'));
    await scrollTo(tester, key('place-${tiberias.id}'));
    expectInsideWindow(tester, key('place-${tiberias.id}'));
    expect(tester.takeException(), isNull);
  });
}
