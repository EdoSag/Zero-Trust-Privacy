import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../phone/phone_providers.dart';
import '../probe/device_probe.dart';

/// What deep mode shows: Android's own record of which app last used one
/// of these, and when.
enum UseKind { camera, microphone, location, contacts }

UseKind? useKindOf(String op) => switch (op) {
  'android:camera' => UseKind.camera,
  'android:record_audio' => UseKind.microphone,
  'android:fine_location' || 'android:coarse_location' => UseKind.location,
  'android:read_contacts' => UseKind.contacts,
  _ => null,
};

/// One app and one kind: the last time it used it, the last time Android
/// refused it, and whether it is using it right now.
class AppUse {
  const AppUse({
    required this.package,
    required this.kind,
    this.lastUsed,
    this.lastRefused,
    this.now = false,
  });

  final String package;
  final UseKind kind;
  final DateTime? lastUsed;
  final DateTime? lastRefused;
  final bool now;

  /// Most recent first; one in use right now before any other.
  static int newestFirst(AppUse a, AppUse b) {
    if (a.now != b.now) return a.now ? -1 : 1;
    final at = a.lastUsed ?? a.lastRefused;
    final bt = b.lastUsed ?? b.lastRefused;
    if (at == null || bt == null) return at == null ? 1 : -1;
    return bt.compareTo(at);
  }
}

/// Deep mode on this phone.
class DeepUse {
  const DeepUse({
    required this.granted,
    required this.works,
    this.uses = const [],
    this.problem,
  });

  factory DeepUse.from(DeepModeReport report) {
    DateTime? time(int ms) =>
        ms > 0 ? DateTime.fromMillisecondsSinceEpoch(ms) : null;
    DateTime? later(DateTime? a, DateTime? b) =>
        a == null ? b : (b == null || a.isAfter(b) ? a : b);
    final merged = <(String, UseKind), AppUse>{};
    for (final entry in report.entries) {
      final kind = useKindOf(entry.op);
      if (kind == null || entry.package == DeepModeReport.ownPackage) continue;
      final used = time(entry.lastAccess);
      final refused = time(entry.lastReject);
      if (used == null && refused == null && !entry.running) continue;
      final key = (entry.package, kind);
      final before = merged[key];
      merged[key] = AppUse(
        package: entry.package,
        kind: kind,
        lastUsed: later(before?.lastUsed, used),
        lastRefused: later(before?.lastRefused, refused),
        now: (before?.now ?? false) || entry.running,
      );
    }
    final failed = report.attempts.where((a) => !a.ok && a.error != null);
    return DeepUse(
      granted: report.permissionGranted,
      works: report.works,
      uses: merged.values.toList()..sort(AppUse.newestFirst),
      problem: failed.isEmpty ? null : failed.last.error,
    );
  }

  /// The computer step was done: GET_APP_OPS_STATS is granted.
  final bool granted;

  /// Android gave a record of other apps.
  final bool works;
  final List<AppUse> uses;

  /// Android's own words when it refused.
  final String? problem;

  List<AppUse> of(UseKind kind) => [
    for (final use in uses)
      if (use.kind == kind) use,
  ];

  List<AppUse> forApp(String package) => [
    for (final use in uses)
      if (use.package == package) use,
  ];

  /// Apps that used any of these since [since], or are using one now.
  int appsSince(DateTime since) => {
    for (final use in uses)
      if (use.now || (use.lastUsed?.isAfter(since) ?? false)) use.package,
  }.length;
}

/// Read again with each reading of the phone.
final deepUseProvider = FutureProvider<DeepUse>((ref) async {
  ref.watch(phoneProvider.select((phone) => phone.value));
  return DeepUse.from(await ref.watch(deviceProbeProvider).deepMode());
});

/// The command that grants deep mode, run once on a computer.
const deepModeCommand =
    'adb shell pm grant dev.sagron.zerotrustprivacy '
    'android.permission.GET_APP_OPS_STATS';
