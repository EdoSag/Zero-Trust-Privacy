import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import 'app/app_gate.dart';
import 'app_info.dart';
import 'app/incoming_links.dart';
import 'app/privacy_config.dart';
import 'daily/daily_check.dart';
import 'daily/daily_run.dart';
import 'trackers/local_move.dart';
import 'l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');
  await Supabase.initialize(
    url: dotenv.env['SUPABASE_URL']!,
    publishableKey: dotenv.env['SUPABASE_ANON_KEY']!,
    // Names this app on the account page's list of sign-ins: the app and
    // the system, nothing about the phone itself.
    headers: {'User-Agent': signInName},
  );
  unawaited(IncomingLinks.listen());
  // English or Hebrew, as picked in Settings, from the first frame.
  await ZtLanguageController.preload();
  runApp(
    ProviderScope(
      overrides: [
        ztAppConfigProvider.overrideWithValue(privacyAppConfig),
        // Scan results kept without an account move into it too.
        ztLocalMoveSourceProvider.overrideWith(
          (ref) => ref.watch(privacyLocalMoveSourceProvider),
        ),
      ],
      child: const ZeroTrustPrivacyApp(),
    ),
  );
}

/// The daily check of What changed, started by Android once a day with no
/// screen (DailyCheck.kt). No account, no network: it reads the phone and
/// the apps, and keeps what it finds sealed on the phone.
@pragma('vm:entry-point')
Future<void> dailyCheck() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  const host = ChannelDailyHost();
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

class ZeroTrustPrivacyApp extends ConsumerWidget {
  const ZeroTrustPrivacyApp({super.key, this.home = const AppGate()});

  final Widget home;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ZtThemeBuilder(
      builder: (context, theme, darkTheme, mode) => MaterialApp(
        // On-device task switcher label; the store name is Zero-Trust
        // Privacy.
        title: 'ZT Privacy',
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
        home: ZtSignInHandoffScope(child: home),
        // Any touch on any screen counts as activity for auto-lock.
        builder: (BuildContext context, Widget? child) => Listener(
          onPointerDown: (_) =>
              ref.read(vaultControllerProvider.notifier).touch(),
          child: child,
        ),
      ),
    );
  }
}
