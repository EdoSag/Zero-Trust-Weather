/// The version shown in the app. test/app_info_test.dart keeps it the same
/// as the one in pubspec.yaml.
const String appVersion = '0.1.1';

/// The build number, given by the release build.
const String appBuild = String.fromEnvironment('ZT_BUILD', defaultValue: 'dev');
