import 'package:flutter/material.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

/// Weather's accent in the suite (sky blue). The brand seed (indigo) is
/// shared by every app.
const Color weatherAccent = Color(0xFF38BDF8);

/// Weather in the suite. Not in the core's `ZtSuite` list yet, so the other
/// apps don't link to it before it is released.
const ZtSuiteApp weatherSuiteApp = ZtSuiteApp(
  appId: 'weather',
  name: 'Weather',
  tagline: 'The forecast, without sharing your location',
  icon: Icons.wb_sunny_outlined,
  accent: weatherAccent,
  androidPackage: 'dev.sagron.zerotrustweather',
);

const ZtAppConfig weatherAppConfig = ZtAppConfig(
  appId: 'weather',
  displayName: 'Zero-Trust Weather',
  accent: weatherAccent,
  // Nothing to lock: a list of towns and their forecast.
  autoLockAfter: null,
);

/// Weather has no account: the places you pick stay on this device. The
/// shared settings screen then shows only what needs no account (language,
/// theme, the app's own rows, About), as in ZT Doctor.
class NoAccountBackend implements AccountBackend {
  const NoAccountBackend();

  @override
  String? get currentUserId => null;

  @override
  String? get currentEmail => null;

  @override
  Future<void> signOut() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('ZT Weather has no account');
}
