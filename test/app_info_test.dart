import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_weather/app_info.dart';

void main() {
  test('the version shown in the app is the one in pubspec.yaml', () {
    expect(
      File('pubspec.yaml').readAsStringSync(),
      contains(RegExp('^version: $appVersion\\+', multiLine: true)),
    );
  });

  test('the app never carries cryptography_flutter', () {
    // It breaks the shared core's key derivation in the other apps, and
    // the rule is the same for every Zero-Trust app.
    expect(
      File('pubspec.lock').readAsStringSync(),
      isNot(contains('cryptography_flutter')),
    );
  });

  test('the app carries no location or tracking package', () {
    final lock = File('pubspec.lock').readAsStringSync();
    for (final package in [
      'geolocator',
      'location',
      'geocoding',
      'firebase',
      'google_mobile_ads',
      'sentry',
    ]) {
      expect(
        lock,
        isNot(contains(RegExp('^  $package', multiLine: true))),
        reason: package,
      );
    }
  });

  test('Android asks for the internet and nothing else', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    final asked = {
      for (final m in RegExp(
        r'<uses-permission[^>]*android:name="([^"]+)"[^>]*>',
      ).allMatches(manifest))
        // A line with tools:node="remove" takes a library's permission out.
        if (!m.group(0)!.contains('tools:node="remove"')) m.group(1)!,
    };
    expect(asked, {'android.permission.INTERNET'});
    // The point of the app: it can't know where the phone is.
    expect(manifest, isNot(contains('LOCATION')));
  });

  test('the build that is released checks the same permission list', () {
    final workflow = File(
      '.github/workflows/android-apk.yml',
    ).readAsStringSync();
    expect(workflow, contains('android.permission.INTERNET'));
    expect(workflow, isNot(contains('LOCATION')));
  });
}
