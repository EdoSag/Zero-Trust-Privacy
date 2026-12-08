import 'package:flutter/foundation.dart';

/// Shown in the app and written into every phone test report. Kept equal to
/// the version in `pubspec.yaml` by `test/app_info_test.dart`.
const String appVersion = '0.20.0';

/// The build number GitHub gave this APK, `dev` for a local build.
const String appBuild = String.fromEnvironment('ZT_BUILD', defaultValue: 'dev');

/// What the app tells the account server it is when it signs in, so the
/// ZT account page can name it: "ZT Privacy/0.11.0 (android)".
String get signInName =>
    'ZT Privacy/$appVersion (${defaultTargetPlatform.name})';
