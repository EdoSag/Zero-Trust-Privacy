import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../choices/choices.dart';
import '../l10n/generated/app_l10n.dart';
import '../probe/device_probe.dart';
import '../rules/score.dart';
import '../trackers/tracker_providers.dart';
import '../widget/privacy_summary.dart';
import '../widget/score_widget.dart';
import 'phone_snapshot.dart';

/// How the app reads the phone. Tests put a made-up phone here.
final deviceProbeProvider = Provider<DeviceProbe>(
  (ref) => const ChannelDeviceProbe(),
);

/// The phone as it is now. Read when the dashboard opens and again each
/// time the app comes back to the front, since the user has usually just
/// changed something in Settings.
class Phone extends AsyncNotifier<PhoneSnapshot> {
  @override
  Future<PhoneSnapshot> build() => readPhone(ref.watch(deviceProbeProvider));

  /// Reads again. What is on screen stays until the new reading is in, so
  /// coming back from Settings does not flash an empty page.
  Future<void> refresh() async {
    // The first reading is still on its way: it is fresh enough.
    if (_reading || (state.isLoading && !state.hasValue)) return;
    _reading = true;
    try {
      final next = await AsyncValue.guard(
        () => readPhone(ref.read(deviceProbeProvider)),
      );
      // A reading that fails does not wipe a good one already on screen.
      if (next.hasValue || !state.hasValue) state = next;
    } finally {
      _reading = false;
    }
  }

  bool _reading = false;
}

final phoneProvider = AsyncNotifierProvider<Phone, PhoneSnapshot>(Phone.new);

/// The findings and the score: the phone and what the scan for tracker
/// code found in its apps, less what the user is fine with.
final reportProvider = Provider<AsyncValue<PrivacyReport>>((ref) {
  final choices = ref.watch(choicesProvider);
  // Waits for the choices, so the score does not start low and jump up.
  // Choices that cannot be read count as none.
  if (choices.isLoading && !choices.hasValue) return const AsyncLoading();
  final accepted = choices.value?.accepted ?? const <String>{};
  // The same for what earlier scans found, which is read in a moment.
  if (ref.watch(trackerScansProvider.select((scan) => scan.starting))) {
    return const AsyncLoading();
  }
  final trackers = ref.watch(trackerResultsProvider);
  return ref
      .watch(phoneProvider)
      .whenData(
        (phone) =>
            PrivacyReport(phone: phone, accepted: accepted, trackers: trackers),
      );
});

/// Notes the score in the history on the phone whenever it settles: once
/// the tracker scan is not running, so a half-done scan is never kept.
/// The home screen widget gets the same score, with how many things are
/// open, and so do other ZT apps on this phone (counts only).
final scoreRecorderProvider = Provider<void>((ref) {
  void record(AsyncValue<PrivacyReport>? _, AsyncValue<PrivacyReport> next) {
    final report = next.value;
    if (report == null) return;
    final scan = ref.read(trackerScansProvider);
    if (scan.scanning || scan.starting || scan.results == null) return;
    // After this build: writing the history changes the scan's state.
    Future.microtask(() {
      if (!ref.mounted) return;
      ref.read(trackerScansProvider.notifier).recordScore(report);
      final now = DateTime.now();
      final view = ScoreWidgetView.of(
        lookupAppL10n(_appLanguage(ref.read(ztLanguageProvider))),
        report,
        now,
      );
      ref.read(scoreWidgetProvider).show(view);
      ref.read(privacySummaryProvider).publish(report, now);
    });
  }

  ref.listen(reportProvider, record, fireImmediately: true);
});

/// The app's language: the one picked in its settings, or the phone's.
/// English or Hebrew.
Locale _appLanguage(Locale? picked) =>
    (picked ?? PlatformDispatcher.instance.locale).languageCode == 'he'
    ? const Locale('he')
    : const Locale('en');
