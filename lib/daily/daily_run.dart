import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../l10n/l10n.dart';
import '../phone/phone_providers.dart';
import '../trackers/scan_cache.dart';
import '../trackers/tracker_providers.dart';
import 'daily_check.dart';

/// How long the daily check gives itself. Android stops it at ten minutes;
/// what was read by then is kept, and the next check goes on from there.
const dailyCheckLimit = Duration(minutes: 8);

/// What the daily check did.
enum DailyOutcome {
  /// Off, or never switched on through the app on this phone.
  off,

  /// Nothing new since the last check.
  nothingNew,

  /// New changes: a notification was asked for.
  told,

  /// Ran out of time; what was read is kept.
  timedOut,
}

/// The daily check, run by Android once a day without a screen (see
/// DailyCheck.kt): reads the phone and the apps installed or updated since
/// the last look, exactly as opening the app does, and posts one
/// notification when What changed has something new. The notification
/// says how many changes there are, never which apps: it shows on a
/// screen anyone may see.
///
/// [overrides] stand in for the phone and the scanner in tests.
Future<DailyOutcome> runDailyCheck({
  required PreferencesStore store,
  required DailyHost host,
  required Future<Directory> Function() folder,
  List<Override> overrides = const [],
  Duration limit = dailyCheckLimit,
  Locale? phoneLocale,
}) async {
  final userId = await DailyCheckStore.userOf(store);
  final phoneKey = await DailyCheckStore.keyOf(store);
  if (userId == null || phoneKey == null) return DailyOutcome.off;

  final directory = await folder();
  final cache = SealedFileScanCache(
    SealedFileScanCache.fileIn(directory, userId, phone: true),
    await SealedFileScanCache.phoneKeyFrom(phoneKey),
  );
  phoneKey.fillRange(0, phoneKey.length, 0);
  final unseenBefore = (await cache.load())?.unseen ?? 0;

  final container = ProviderContainer(
    overrides: [
      scanCacheProvider.overrideWith((ref) async => cache),
      // Nobody is looking: there is no screen to keep unlocked.
      scanActivityProvider.overrideWithValue(() {}),
      ...overrides,
    ],
  );
  try {
    await container.read(phoneProvider.future);
    final scans = container.listen(trackerScansProvider, (_, _) {});
    final done = DateTime.now().add(limit);
    var finished = false;
    while (DateTime.now().isBefore(done)) {
      final state = scans.read();
      if (state.results != null && !state.scanning && !state.starting) {
        finished = true;
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    final notifier = container.read(trackerScansProvider.notifier);
    if (!finished) {
      // Stopped where it is: the apps read so far are written down.
      container.invalidate(trackerScansProvider);
    }
    await notifier.saved();
    if (!finished) return DailyOutcome.timedOut;

    final unseen = scans.read().unseenChanges;
    if (unseen <= unseenBefore) return DailyOutcome.nothingNew;
    final l = lookupAppL10n(await _language(store, phoneLocale));
    await host.notify(
      channel: l.dailyCheckChannel,
      title: l.changesTile,
      text: l.changesTileNew(unseen),
    );
    return DailyOutcome.told;
  } finally {
    container.dispose();
    cache.close();
  }
}

/// The language picked in the app's settings (the core keeps it), or the
/// phone's when the app follows the phone. English or Hebrew.
Future<Locale> _language(PreferencesStore store, Locale? phoneLocale) async {
  String? picked;
  try {
    picked = await store.read('language');
  } on Object {
    picked = null;
  }
  final code = picked == 'phone'
      ? (phoneLocale ?? PlatformDispatcher.instance.locale).languageCode
      : picked;
  return code == 'he' ? const Locale('he') : const Locale('en');
}
