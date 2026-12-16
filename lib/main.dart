import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import 'app/app_gate.dart';
import 'app_info.dart';
import 'app/privacy_config.dart';
import 'daily/daily_check.dart';
import 'daily/daily_run.dart';
import 'trackers/local_move.dart';
import 'l10n/l10n.dart';

/// The core's start (ztRunApp): the language picked in Settings, the
/// account server, the links in account emails (ZtEmailLinks), then the
/// app. The daily check below starts without any of it.
Future<void> main() => ztRunApp(
      config: privacyAppConfig,
      beforeStart: () => dotenv.load(fileName: '.env'),
      // Names this app on the account page's list of sign-ins: the app and
      // the system, nothing about the phone itself.
      server: () =>
          ZtServer.fromEnv(dotenv.env, headers: {'User-Agent': signInName}),
      overrides: [
        // Scan results kept without an account move into it too.
        ztLocalMoveSourceProvider.overrideWith(
          (ref) => ref.watch(privacyLocalMoveSourceProvider),
        ),
      ],
      app: const ZeroTrustPrivacyApp(),
    );

/// The daily check of What changed, started by Android once a day with no
/// screen (the core's ZtJobs; see ChannelDailyHost.job). No account, no
/// network: it reads the phone and the apps, and keeps what it finds
/// sealed on the phone.
@pragma('vm:entry-point')
Future<void> dailyCheck() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  const host = ChannelDailyHost();
  // The app is open with its results: it does the same check itself.
  // Tried again in an hour.
  if (!await host.claimedForCheck()) {
    await host.finish(retry: true);
    return;
  }
  try {
    await runDailyCheck(
      store: SecurePreferencesStore(),
      host: host,
      folder: getApplicationSupportDirectory,
    );
  } on Object {
    // Tried again tomorrow, or when the app opens.
  } finally {
    await host.finish();
  }
}

class ZeroTrustPrivacyApp extends StatelessWidget {
  const ZeroTrustPrivacyApp({super.key, this.home = const AppGate()});

  final Widget home;

  @override
  Widget build(BuildContext context) => ZtAppFrame(
        // On-device task switcher label; the store name is Zero-Trust
        // Privacy.
        title: 'ZT Privacy',
        debugShowCheckedModeBanner: false,
        localizationsDelegates: const [AppL10n.delegate],
        home: home,
      );
}
