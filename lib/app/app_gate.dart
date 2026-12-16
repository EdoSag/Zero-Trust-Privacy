import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../ui/privacy_home.dart';
import '../widget/privacy_summary.dart';
import '../widget/score_widget.dart';
import 'privacy_config.dart';

/// The shared account gate ([ZtAccountGate]) around the dashboard.
///
/// With an account: sign in, unlock with the password or biometrics,
/// recovery key first. Without one ("Use without an account"): scans,
/// choices and the daily check's results stay on this device under a key
/// made on the device, and unlock with the phone's screen lock or the app
/// passcode. Signing in later offers to move them into the account.
class AppGate extends ConsumerWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ZtAccountGate(
        // The links in account emails (the core's ZtEmailLinks, started by
        // ztRunApp): https://zerotrust.bz/auth/confirmed/ and
        // https://zerotrust.bz/auth/privacy/, as before.
        emailRedirectTo: ZtEmailLinks.confirmed,
        passwordResetRedirectTo: ZtEmailLinks.passwordResetFor(
          privacyAppConfig.appId,
        ),
        // Signed out: the home screen widget no longer shows the score, nor do
        // other ZT apps.
        onSignedOut: () {
          ref.read(scoreWidgetProvider).clear();
          ref.read(privacySummaryProvider).clear();
        },
        home: (_) => const PrivacyHome(),
      );
}
