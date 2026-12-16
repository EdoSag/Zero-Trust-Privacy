import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

/// The Android side of the daily check: the core's background jobs
/// (ZtJobs, on Android's JobScheduler) and its notification
/// (ZtBackground), and DailyCheck.kt, which keeps the scan results file to
/// one of the app's screen and the check at a time. Tests put a made-up one
/// here.
abstract class DailyHost {
  /// Once a day from now on, also after the phone restarts.
  Future<void> schedule();
  Future<void> cancel();
  Future<bool> notificationsAllowed();

  /// Asks Android to let the app notify (Android 13 and newer ask the
  /// user). True when it may.
  Future<bool> askNotifications();

  /// The app's screen asks for the scan results file, which the daily
  /// check also writes. False while the check runs: it is asked to stop,
  /// and the app asks again in a moment. The check does not start while
  /// the app holds the file.
  Future<bool> claim();

  /// The app's screen is done with the file (locked, or closed).
  Future<void> release();

  /// From the daily check only: the app was opened and wants the file.
  Future<bool> stopAsked();

  /// From the daily check only. False when Android did not show it.
  Future<bool> notify({
    required String channel,
    required String title,
    required String text,
  });

  /// From the daily check only: it is done, Android may stop it.
  Future<void> finish();
}

class ChannelDailyHost implements DailyHost {
  const ChannelDailyHost();

  static const _channel = MethodChannel('zt_privacy/daily');

  /// The daily check as Android runs it: about once a day, when the
  /// battery is not low, the entrypoint `dailyCheck` in lib/main.dart.
  /// When it has to wait for the app, it is tried again an hour later,
  /// then two, and so on. The name and the conditions are the ones the
  /// check had on WorkManager; [ZtExistingJob.keep] leaves a check that is
  /// already waiting alone, so opening the app does not push it back.
  static const job = ZtJob.periodic(
    name: 'zt_privacy_daily_check',
    entrypoint: 'dailyCheck',
    every: Duration(days: 1),
    constraints: ZtJobConstraints(batteryNotLow: true),
    backoff: ZtJobBackoff.linear,
    backoffDelay: Duration(hours: 1),
    // A first reading of every app can take minutes; Android gives a job
    // ten. The check itself stops at eight (dailyCheckLimit).
    timeout: Duration(minutes: 9),
    existing: ZtExistingJob.keep,
  );

  /// The notification of the daily check: the same channel and id as
  /// before, so a person's choices for it stay.
  static const notificationChannel = 'daily_check';
  static const notificationId = 4301;

  /// Not on Android (tests, a desktop run): there is no daily check.
  Future<T?> _call<T>(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<T>(method, arguments);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> schedule() async {
    // The check that WorkManager kept before this version, if Android
    // still has it: it can't run any more.
    await _call<void>('forgetOldWork');
    try {
      await ZtJobs.instance.schedule(job);
    } on PlatformException {
      // Android refused it; asked again when the app next opens.
    }
  }

  @override
  Future<void> cancel() async {
    try {
      await ZtJobs.instance.cancel(job.name);
    } on PlatformException {
      // Nothing waiting.
    }
    // Takes the notification away, and any check WorkManager kept.
    await _call<void>('cancel');
  }

  @override
  Future<bool> notificationsAllowed() async =>
      await _call<bool>('notificationsAllowed') ?? false;

  @override
  Future<bool> askNotifications() async =>
      await _call<bool>('askNotifications') ?? false;

  @override
  Future<bool> claim() async => await _call<bool>('claim') ?? true;

  @override
  Future<void> release() => _call<void>('release');

  /// From the daily check only: whether it has the scan results file. False
  /// while the app's screen holds it; the check then asks to be tried again
  /// later ([finish] with retry).
  Future<bool> claimedForCheck() async => await _call<bool>('claimed') ?? true;

  @override
  Future<bool> stopAsked() async => await _call<bool>('stopAsked') ?? false;

  @override
  Future<bool> notify({
    required String channel,
    required String title,
    required String text,
  }) async {
    try {
      return await ZtBackground.instance.notify(
        ZtNotification(
          channelId: notificationChannel,
          channelName: channel,
          id: notificationId,
          title: title,
          text: text,
          smallIcon: 'ic_notification',
        ),
      );
    } on Object {
      return false;
    }
  }

  /// [retry] asks Android to run the check again after its back-off.
  @override
  Future<void> finish({bool retry = false}) =>
      ZtBackground.instance.finish(retry: retry);
}

final dailyHostProvider = Provider<DailyHost>(
  (ref) => const ChannelDailyHost(),
);

/// Whose vault is open on this phone: the account's id, or 'local' when
/// the app is used without an account. Null while locked. Tests set their
/// own.
final currentUserIdProvider = Provider<String?>(
  (ref) => ref.watch(ztVaultOwnerProvider),
);

/// Where the daily check's choice and the phone's own key are kept:
/// Android's keystore, never the account. Tests keep them in memory.
final privacyPreferencesProvider = Provider<PreferencesStore>(
  (ref) => SecurePreferencesStore(),
);

/// What the daily check keeps in [PreferencesStore].
abstract final class DailyCheckStore {
  /// The account the daily check is on for; empty when it is off.
  static const user = 'privacy_daily_check_user';

  /// The phone-only key the scan results are sealed with while the daily
  /// check is on, base64.
  static const phoneKey = 'privacy_phone_scan_key';

  /// The account the daily check is on for, or null.
  static Future<String?> userOf(PreferencesStore store) async {
    final user = await store.read(DailyCheckStore.user);
    return user == null || user.isEmpty ? null : user;
  }

  /// The phone-only key. Made the first time it is needed when [create];
  /// otherwise null when there is none yet.
  static Future<Uint8List?> keyOf(
    PreferencesStore store, {
    bool create = false,
  }) async {
    final kept = await store.read(phoneKey);
    if (kept != null && kept.isNotEmpty) {
      try {
        final key = base64Decode(kept);
        if (key.length == 32) return key;
      } on FormatException {
        // Damaged: a new one is made below. What it sealed is lost, and
        // the apps are read again.
      }
    }
    if (!create) return null;
    final random = Random.secure();
    final key = Uint8List.fromList([
      for (var i = 0; i < 32; i++) random.nextInt(256),
    ]);
    await store.write(phoneKey, base64Encode(key));
    return key;
  }
}

/// Whether the daily check is on, and whether Android lets it notify.
class DailyCheckState {
  const DailyCheckState({required this.on, this.notifications = true});

  static const off = DailyCheckState(on: false);

  final bool on;

  /// False when the check is on but Android does not let the app notify:
  /// What changed still fills in, without telling.
  final bool notifications;
}

/// The daily check of What changed, for the account that is signed in.
/// Off until the user switches it on. While it is on, the scan results are
/// sealed with a key kept on this phone instead of the account's key, so
/// that the check can run while the app is locked.
class DailyCheck extends AsyncNotifier<DailyCheckState> {
  @override
  Future<DailyCheckState> build() async {
    final userId = ref.watch(currentUserIdProvider);
    final store = ref.watch(privacyPreferencesProvider);
    final host = ref.watch(dailyHostProvider);
    if (userId == null) return DailyCheckState.off;
    final user = await DailyCheckStore.userOf(store);
    if (user == null) return DailyCheckState.off;
    if (user != userId) {
      // Switched on by another account that signed in on this phone: its
      // check stops, and its results were removed with its account.
      await store.write(DailyCheckStore.user, '');
      await host.cancel();
      return DailyCheckState.off;
    }
    // Scheduled again in case Android forgot it (the app's data was
    // restored, or the app was stopped by force). Keeps the time it had.
    await host.schedule();
    return DailyCheckState(
      on: true,
      notifications: await host.notificationsAllowed(),
    );
  }

  Future<void> setOn(bool on) async {
    final userId = ref.read(currentUserIdProvider);
    if (userId == null) return;
    final store = ref.read(privacyPreferencesProvider);
    final host = ref.read(dailyHostProvider);
    if (on) {
      await DailyCheckStore.keyOf(store, create: true);
      await store.write(DailyCheckStore.user, userId);
      await host.schedule();
      final allowed = await host.askNotifications();
      state = AsyncData(DailyCheckState(on: true, notifications: allowed));
    } else {
      await store.write(DailyCheckStore.user, '');
      await host.cancel();
      state = const AsyncData(DailyCheckState.off);
    }
  }

  /// Back from Android's notification settings: asks again.
  Future<void> recheckNotifications() async {
    final current = state.value;
    if (current == null || !current.on) return;
    final allowed = await ref.read(dailyHostProvider).notificationsAllowed();
    if (allowed != current.notifications) {
      state = AsyncData(DailyCheckState(on: true, notifications: allowed));
    }
  }
}

final dailyCheckProvider = AsyncNotifierProvider<DailyCheck, DailyCheckState>(
  DailyCheck.new,
);

/// The monthly check-up reminder: a notification once every
/// [CheckupReminder.every], posted by the daily check. Kept in the phone's
/// key store, for this install only, like the daily check itself.
abstract final class CheckupReminder {
  static const _on = 'privacy_checkup_reminder';
  static const _lastAt = 'privacy_checkup_reminded_at';

  static const every = Duration(days: 30);

  static Future<bool> isOn(PreferencesStore store) async =>
      await store.read(_on) == '1';

  /// Switching it on counts as a reminder now: the first one comes a month
  /// later, not on the next night.
  static Future<void> set(PreferencesStore store, bool on, DateTime now) async {
    await store.write(_on, on ? '1' : '');
    if (on) await store.write(_lastAt, '${now.millisecondsSinceEpoch}');
  }

  /// True when a reminder is due at [now]; notes it as given.
  static Future<bool> due(PreferencesStore store, DateTime now) async {
    if (!await isOn(store)) return false;
    final last = int.tryParse(await store.read(_lastAt) ?? '') ?? 0;
    if (now.millisecondsSinceEpoch - last < every.inMilliseconds) return false;
    await store.write(_lastAt, '${now.millisecondsSinceEpoch}');
    return true;
  }
}

/// Whether the monthly check-up reminder is on, on this phone.
class CheckupReminderSetting extends AsyncNotifier<bool> {
  @override
  Future<bool> build() =>
      CheckupReminder.isOn(ref.watch(privacyPreferencesProvider));

  Future<void> set(bool on) async {
    await CheckupReminder.set(
      ref.read(privacyPreferencesProvider),
      on,
      DateTime.now(),
    );
    state = AsyncData(on);
  }
}

final checkupReminderProvider =
    AsyncNotifierProvider<CheckupReminderSetting, bool>(
  CheckupReminderSetting.new,
);
