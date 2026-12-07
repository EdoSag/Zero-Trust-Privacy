import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../phone/phone_providers.dart';
import '../probe/device_probe.dart';

/// What asking a ZT app how it is protected gave.
enum ProtectionState {
  /// It answered.
  ok,

  /// It is too old to answer: an update with Core's status hook adds it.
  noHook,

  /// It is signed with another key (a test build), so it does not answer.
  otherSigner,

  /// It has the hook but gave nothing, or the question failed.
  noAnswer,
}

/// How a ZT app on this phone is protected, as it last told: how soon it
/// locks, fingerprint unlock, screenshots. Nothing about its data. Read
/// fresh each time, never kept or sent.
class AppProtection {
  const AppProtection(
    this.state, {
    this.autoLock,
    this.stayUnlocked = false,
    this.biometric = false,
    this.local = false,
    this.screenshotsAllowed,
    this.published = false,
  });

  final ProtectionState state;

  /// How soon it locks after leaving the screen; null when it never locks
  /// on its own.
  final Duration? autoLock;
  final bool stayUnlocked;
  final bool biometric;
  final bool local;
  final bool? screenshotsAllowed;

  /// It has told at least once (opened since it got the hook).
  final bool published;

  /// Locks later than this count as slow.
  static const slowLock = Duration(minutes: 15);

  /// Something here is worth changing: it stays unlocked, never locks or
  /// locks late, or screenshots are allowed.
  bool get weak =>
      state == ProtectionState.ok &&
      published &&
      (stayUnlocked ||
          autoLock == null ||
          autoLock! > slowLock ||
          screenshotsAllowed == true);

  /// What the Android side sent, read without trusting its shape.
  factory AppProtection.fromAnswer(Map<Object?, Object?>? answer) {
    switch (answer?['state']) {
      case 'ok':
        final raw = answer?['values'];
        final values = <String, String>{
          if (raw is Map)
            for (final e in raw.entries)
              if (e.key is String && e.value is String)
                e.key as String: e.value as String,
        };
        bool flag(String key) => values[key] == 'true';
        final lock = values['auto_lock'];
        final seconds = lock == null ? null : int.tryParse(lock);
        final allowed = values['screenshots_allowed'];
        final published =
            DateTime.tryParse(values['published_at'] ?? '') != null;
        return AppProtection(
          ProtectionState.ok,
          autoLock: seconds == null ? null : Duration(seconds: seconds),
          stayUnlocked: flag('stay_unlocked'),
          biometric: flag('biometric'),
          local: flag('local'),
          screenshotsAllowed: allowed == null ? null : allowed == 'true',
          published: published,
        );
      case 'no_hook':
        return const AppProtection(ProtectionState.noHook);
      case 'other_signer':
        return const AppProtection(ProtectionState.otherSigner);
      default:
        return const AppProtection(ProtectionState.noAnswer);
    }
  }
}

/// Asks the ZT apps on the phone.
abstract class SuiteStatusSource {
  Future<AppProtection> read(String package);
}

class ChannelSuiteStatusSource implements SuiteStatusSource {
  const ChannelSuiteStatusSource();

  static const _channel = MethodChannel('zt_privacy/suite_status');

  @override
  Future<AppProtection> read(String package) async {
    try {
      return AppProtection.fromAnswer(
        await _channel.invokeMapMethod<Object?, Object?>('read', {
          'package': package,
        }),
      );
    } on MissingPluginException {
      return const AppProtection(ProtectionState.noAnswer);
    } on PlatformException {
      return const AppProtection(ProtectionState.noAnswer);
    }
  }
}

final suiteStatusSourceProvider = Provider<SuiteStatusSource>(
  (ref) => const ChannelSuiteStatusSource(),
);

/// Every other ZT app on this phone, in the suite's order, with how it is
/// protected. Empty until the phone is read.
final suiteProtectionProvider =
    FutureProvider<List<(ZtSuiteApp, AppProtection)>>((ref) async {
      final phone = await ref.watch(phoneProvider.future);
      final source = ref.watch(suiteStatusSourceProvider);
      final apps = [
        for (final app in ZtSuite.apps)
          if (app.androidPackage != DeepModeReport.ownPackage &&
              phone.byPackage.containsKey(app.androidPackage))
            app,
      ];
      final answers = await Future.wait([
        for (final app in apps) source.read(app.androidPackage),
      ]);
      return [for (var i = 0; i < apps.length; i++) (apps[i], answers[i])];
    });
