import '../probe/device_probe.dart';
import '../report/phone_test_results.dart';

/// Everything the dashboard knows about the phone at one moment. Read
/// fresh each time the app comes to the front; never stored and never sent
/// anywhere, because a list of installed apps says a lot about a person.
class PhoneSnapshot {
  PhoneSnapshot({
    required this.takenAt,
    required this.apps,
    this.facts = const {},
    this.accessLists = const {},
    this.specialAccess = const {},
    this.specialUnknown = const {},
    this.usage,
    this.errors = const {},
  });

  final DateTime takenAt;
  final List<InstalledApp> apps;

  /// Settings and facts about the phone by id (`global.adb_enabled`,
  /// `lock.deviceSecure` and so on), as DeviceProbe.kt names them.
  final Map<String, ProbeValue> facts;

  /// Lists Android keeps of who holds some access (`accessibilityServices`,
  /// `deviceAdmins`, `notificationListeners`, `keyboards`, `vpnApps`).
  final Map<String, AccessList> accessLists;

  /// For each [SpecialAccess] permission, the apps that really hold it.
  final Map<String, Set<String>> specialAccess;

  /// For each [SpecialAccess] permission, the apps Android gave no clear
  /// answer about this time. Each of them counts as not holding it in
  /// [specialAccess], which is only a guess.
  final Map<String, Set<String>> specialUnknown;

  /// Null when usage access could not be read at all.
  final UsageReport? usage;

  /// The parts that could not be read, with Android's words.
  final Map<String, String> errors;

  late final Map<String, InstalledApp> byPackage = {
    for (final app in apps) app.package: app,
  };

  /// Apps the user installed, as opposed to the ones that came with the
  /// phone's system.
  late final List<InstalledApp> userApps = [
    for (final app in apps)
      if (!app.system) app,
  ];

  late final Map<String, int> _lastUsed = {
    for (final app in usage?.apps ?? const <AppUsage>[])
      app.package: app.lastUsed,
  };

  /// The text of a fact, or null when Android refused it or has no value.
  String? fact(String id) {
    final value = facts[id];
    if (value == null || !value.ok) return null;
    final text = value.value;
    return text == null || text.isEmpty ? null : text;
  }

  /// A yes/no fact: null when it could not be read.
  bool? flag(String id) => switch (fact(id)) {
    '1' || 'true' => true,
    '0' || 'false' => false,
    _ => null,
  };

  /// GrapheneOS, told by a permission only it has.
  bool get grapheneOs =>
      facts['grapheneos.otherSensorsPermission']?.ok ?? false;

  bool get usageGranted => usage?.granted ?? false;

  /// Usage access is on and Android answered with its history. With the
  /// access on Android can still refuse the question, and "no answer" must
  /// not read as "no app was used".
  bool get lastUsedKnown => usageGranted && usage?.appsError == null;

  /// When the app was last on screen, in milliseconds since 1970. Zero when
  /// Android has no record in the last 90 days; null without usage access
  /// or when Android would not say.
  int? lastUsed(String package) =>
      lastUsedKnown ? (_lastUsed[package] ?? 0) : null;

  late final Map<int, int> _appsByUid = () {
    final count = <int, int>{};
    for (final app in apps) {
      count[app.uid] = (count[app.uid] ?? 0) + 1;
    }
    return count;
  }();

  /// The bytes the app sent and received in the last 90 days, over Wi-Fi
  /// and mobile data together. Null without usage access, when Android
  /// would not say, and for an app that shares its account on the phone
  /// with another app: Android counts those together, and the number would
  /// be put on the wrong one.
  ///
  /// When Android gave only one of the two counts, this is that one alone:
  /// a floor, not the whole. [dataCountComplete] says which.
  int? dataUsed(InstalledApp app) {
    final report = usage;
    if (report == null || !report.granted) return null;
    if (!report.wifi.ok && !report.mobile.ok) return null;
    if (app.uid < 0 || (_appsByUid[app.uid] ?? 0) != 1) return null;
    return (report.wifi.bytesByUid[app.uid] ?? 0) +
        (report.mobile.bytesByUid[app.uid] ?? 0);
  }

  /// Android gave both counts, Wi-Fi and mobile data. With only one of
  /// them, what [dataUsed] gives is "at least", and zero means "not known".
  bool get dataCountComplete =>
      (usage?.wifi.ok ?? false) && (usage?.mobile.ok ?? false);

  /// The apps named in one of Android's lists. A list names a part of an
  /// app (`com.app/.Service`); only the app matters here.
  Set<String> listed(String list) => {
    for (final item in accessLists[list]?.items ?? const <String>[])
      item.split('/').first,
  };

  bool holdsSpecial(String permission, String package) =>
      specialAccess[permission]?.contains(package) ?? false;

  /// Whether [holdsSpecial] is Android's answer rather than a guess.
  bool knowsSpecial(String permission, String package) =>
      !errors.containsKey('accessAnswers') &&
      specialAccess.containsKey(permission) &&
      !(specialUnknown[permission]?.contains(package) ?? false);
}

/// Android's answers about a special access that mean something. Anything
/// else is the error a single question ran into.
const _clearModes = {'allowed', 'foreground', 'default', 'ignored', 'errored'};

bool _clearMode(String mode) =>
    _clearModes.contains(mode) || mode.startsWith('mode ');

/// What Android's direct answer about a special access means, together with
/// the granted flag from the app list. Checked on a Pixel 10 Pro with
/// GrapheneOS on 2026-11-27: "allowed" and "errored" are the user's own
/// choice in Settings, and "default" means "go by the permission's flag".
bool effectiveSpecialAccess({
  required String mode,
  required bool grantedFlag,
}) => switch (mode) {
  'allowed' || 'foreground' => true,
  'default' => grantedFlag,
  _ => false,
};

/// Reads the phone. Only a missing app list is an error: every other part
/// that fails is left empty and named in [PhoneSnapshot.errors].
Future<PhoneSnapshot> readPhone(
  DeviceProbe probe, {
  DateTime Function() now = DateTime.now,
}) async {
  final apps = await probe.apps();
  final errors = <String, String>{};

  Future<T> part<T>(String name, Future<T> Function() read, T empty) async {
    try {
      return await read();
    } catch (e) {
      errors[name] = e.toString();
      return empty;
    }
  }

  final facts = await part('device', probe.device, const <ProbeValue>[]);
  final lists = await part(
    'specialAccess',
    probe.specialAccess,
    const <String, AccessList>{},
  );
  final unknown = <String, Set<String>>{};
  final special = await part('accessAnswers', () async {
    final held = <String, Set<String>>{};
    for (final access in SpecialAccess.all) {
      final asking = [
        for (final app in apps)
          if (app.requests(access.permission)) app,
      ];
      final modes = await probe.specialAccessModes([
        for (final app in asking)
          AccessQuery(op: access.op, uid: app.uid, package: app.package),
      ]);
      held[access.permission] = {
        for (var i = 0; i < asking.length && i < modes.length; i++)
          if (effectiveSpecialAccess(
            mode: modes[i],
            grantedFlag: asking[i].holds(access.permission),
          ))
            asking[i].package,
      };
      unknown[access.permission] = {
        for (var i = 0; i < asking.length; i++)
          if (i >= modes.length || !_clearMode(modes[i])) asking[i].package,
      };
    }
    return held;
  }, const <String, Set<String>>{});
  final usage = await part<UsageReport?>('usage', probe.usage, null);
  final usageError = usage?.appsError;
  if (usageError != null) errors['usage'] = usageError;

  return PhoneSnapshot(
    takenAt: now(),
    apps: apps,
    facts: {for (final fact in facts) fact.id: fact},
    accessLists: lists,
    specialAccess: special,
    specialUnknown: unknown,
    usage: usage,
    errors: errors,
  );
}
