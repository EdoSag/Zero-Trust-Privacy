import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:zero_trust_core/zero_trust_core.dart';

import '../history/score_history.dart';
import 'changes.dart';
import 'tracker_results.dart';

/// What earlier scans found, so an app is read again only after it is
/// updated or the tracker list changes, and what was noticed to change
/// from one look at the phone to the next.
class ScanMemory {
  ScanMemory({
    required this.listVersion,
    this.system = '',
    this.baselined = false,
    this.seenAt = 0,
    this.heldBaselined = false,
    Map<String, AppTrackers>? apps,
    Map<String, List<String>>? asked,
    Map<String, List<String>>? held,
    Map<String, List<String>>? unread,
    Set<String>? fresh,
    List<Change>? changes,
    List<ScorePoint>? history,
  }) : apps = apps ?? {},
       asked = asked ?? {},
       held = held ?? {},
       unread = unread ?? {},
       fresh = fresh ?? {},
       changes = changes ?? [],
       history = history ?? [];

  factory ScanMemory.fromJson(Map<String, Object?> json) => ScanMemory(
    listVersion: json['list'] as String? ?? '',
    system: json['system'] as String? ?? '',
    baselined: json['baselined'] == true,
    seenAt: (json['seenAt'] as num?)?.toInt() ?? 0,
    heldBaselined: json['heldBaselined'] == true,
    apps: {
      for (final entry in ((json['apps'] as Map?) ?? const {}).entries)
        entry.key as String: AppTrackers.fromJson(
          (entry.value as Map).cast<String, Object?>(),
        ),
    },
    asked: {
      for (final entry in ((json['asked'] as Map?) ?? const {}).entries)
        entry.key as String: [
          for (final name in entry.value as List)
            if (name is String) name,
        ],
    },
    held: _lists(json['held']),
    unread: _lists(json['unread']),
    fresh: {
      for (final package in (json['fresh'] as List?) ?? const [])
        if (package is String) package,
    },
    changes: [
      for (final change in (json['changes'] as List?) ?? const [])
        if (Change.fromJson((change as Map).cast<String, Object?>())
            case final change?)
          change,
    ],
    history: [
      for (final point in (json['history'] as List?) ?? const [])
        if (point is Map) ScorePoint.fromJson(point.cast<String, Object?>()),
    ],
  );

  /// The most changes kept; older ones fall off the end of the list.
  static const mostChanges = 200;

  /// [TrackerList.version] the results in [apps] were found with.
  String listVersion;

  /// The build of Android the system's own apps were read on. An update
  /// of the phone replaces them without changing their dates.
  String system;

  /// Scan results by package name.
  final Map<String, AppTrackers> apps;

  /// The phone was looked at once before: from then on an app that is not
  /// in [asked] is a newly installed one.
  bool baselined;

  /// For each of the user's apps, the sensitive permissions it asked for
  /// when the phone was last looked at.
  final Map<String, List<String>> asked;

  /// For each of the user's apps, the strong access it held when the phone
  /// was last looked at ([ChangeKind.accessTurnedOn]). A sensitive
  /// permission stays here once seen held, as long as the app asks for it:
  /// "only this time" would otherwise be told again at every look.
  final Map<String, List<String>> held;

  /// For each of the user's apps, the access Android never answered about
  /// since the app was first seen. Its first answer is the starting point,
  /// not a change. Apps with nothing unread are left out.
  final Map<String, List<String>> unread;

  /// [held] was filled once: from then on an app that is not in it is a
  /// newly installed one.
  bool heldBaselined;

  /// Newly installed apps whose code was not read yet.
  final Set<String> fresh;

  /// What changed, oldest first.
  final List<Change> changes;

  /// When the user last opened the list of changes.
  int seenAt;

  /// The score on each day the app was opened ([ScoreHistory]).
  List<ScorePoint> history;

  /// Changes noticed since the user last opened the list.
  int get unseen => changes.where((change) => change.at > seenAt).length;

  void addChange(Change change) {
    changes.add(change);
    if (changes.length > mostChanges) {
      changes.removeRange(0, changes.length - mostChanges);
    }
  }

  Map<String, Object?> toJson() => {
    'list': listVersion,
    'system': system,
    'baselined': baselined,
    'seenAt': seenAt,
    'apps': {for (final entry in apps.entries) entry.key: entry.value.toJson()},
    'asked': asked,
    'held': held,
    'unread': unread,
    'heldBaselined': heldBaselined,
    'fresh': fresh.toList(),
    'changes': [for (final change in changes) change.toJson()],
    'history': [for (final point in history) point.toJson()],
  };
}

/// Where scan results are kept between two runs of the app.
///
/// They stay on this phone. Which apps are installed says a lot about a
/// person, so the results are never put in the account, where they would
/// sync to the server, even encrypted.
abstract class ScanCache {
  /// Null when there is nothing kept, or it cannot be read.
  Future<ScanMemory?> load();
  Future<void> save(ScanMemory memory);
}

/// Keeps nothing: every unlock reads the apps afresh. Stands in when the
/// phone gives the app no folder to keep the file in.
class NoScanCache implements ScanCache {
  const NoScanCache();

  @override
  Future<ScanMemory?> load() async => null;

  @override
  Future<void> save(ScanMemory memory) async {}
}

/// One file in the app's own folder, sealed with a key made from the
/// account's key for this app: without the vault open it cannot be read.
/// While the daily check is on, the file is sealed with a key kept on this
/// phone instead ([phoneKeyFrom]), so the check can run while the app is
/// locked.
class SealedFileScanCache implements ScanCache {
  /// Takes [key] as its own and wipes it in [close].
  SealedFileScanCache(this.file, Uint8List key) : _key = key;

  /// The key for the file, from the account's key for this app.
  static Future<Uint8List> keyFrom(List<int> appKey) =>
      Kdf.hkdf(appKey, _purpose);

  /// The key for the file while the daily check is on, from the phone's
  /// own key.
  static Future<Uint8List> phoneKeyFrom(List<int> phoneKey) =>
      Kdf.hkdf(phoneKey, _phonePurpose);

  /// The file of one account, in [folder]: [phone] for the one sealed with
  /// the phone's own key.
  static File fileIn(Directory folder, String userId, {bool phone = false}) =>
      File('${folder.path}/$_prefix$userId${phone ? _phoneSuffix : _suffix}');

  /// The file of [userId] in [folder], sealed with [accountKey] (from
  /// [keyFrom]) or, when [daily], with [phoneKey] (the phone's own key, as
  /// it is kept). A file kept the other way is moved over first, so that
  /// switching the daily check on or off keeps what changed. Takes both
  /// keys as its own.
  static Future<SealedFileScanCache> openFor({
    required Directory folder,
    required String userId,
    required Uint8List accountKey,
    Uint8List? phoneKey,
    bool daily = false,
  }) async {
    final account = SealedFileScanCache(fileIn(folder, userId), accountKey);
    SealedFileScanCache? phone;
    if (phoneKey != null) {
      try {
        phone = SealedFileScanCache(
          fileIn(folder, userId, phone: true),
          await phoneKeyFrom(phoneKey),
        );
      } finally {
        phoneKey.fillRange(0, phoneKey.length, 0);
      }
    }
    final current = daily && phone != null ? phone : account;
    final other = identical(current, phone) ? account : phone;
    if (other != null && _exists(other.file)) {
      if (!_exists(current.file)) {
        final kept = await other.load();
        if (kept != null) await current.save(kept);
      }
      try {
        await other.file.delete();
      } on FileSystemException {
        // Removed by [removeOthers] next time.
      }
    }
    other?.close();
    await removeOthers(folder, current.file);
    return current;
  }

  static bool _exists(File file) {
    try {
      return file.existsSync();
    } on FileSystemException {
      return false;
    }
  }

  /// Removes what other accounts left in [folder]. Without their keys the
  /// files are noise, and a list of apps should not outlive its account.
  /// The files of data kept without an account stay: they move into the
  /// account with that data ([adoptLocal]), or stay with it.
  static Future<void> removeOthers(Directory folder, File keep) async {
    final local = '$_prefix$ztLocalOwnerId.';
    try {
      await for (final entry in folder.list()) {
        final name = entry.uri.pathSegments.last;
        if (entry is File &&
            name.startsWith(_prefix) &&
            !name.startsWith(local) &&
            name != keep.uri.pathSegments.last) {
          await entry.delete();
        }
      }
    } on FileSystemException {
      // Left for the next time the app opens.
    }
  }

  /// Data kept without an account is moving into [userId]'s account: its
  /// scan results and history (sealed with the key of the data on this
  /// device, [localAppKey], or with the phone's own key while the daily
  /// check is on) become the account's, sealed with [accountAppKey]. What
  /// the account already keeps here stays as it is. Copies only: the files
  /// without an account go with [removeLocal] once the move is done.
  static Future<void> adoptLocal({
    required Directory folder,
    required String userId,
    required List<int> localAppKey,
    required List<int> accountAppKey,
  }) async {
    final target = fileIn(folder, userId);
    final targetPhone = fileIn(folder, userId, phone: true);
    if (_exists(target) || _exists(targetPhone)) return;
    final localPhone = fileIn(folder, ztLocalOwnerId, phone: true);
    if (_exists(localPhone)) {
      // The phone's own key seals it either way: the same file will do.
      await localPhone.copy(targetPhone.path);
      return;
    }
    final from = SealedFileScanCache(
      fileIn(folder, ztLocalOwnerId),
      await keyFrom(localAppKey),
    );
    final into = SealedFileScanCache(target, await keyFrom(accountAppKey));
    try {
      final kept = await from.load();
      if (kept != null) await into.save(kept);
    } finally {
      from.close();
      into.close();
    }
  }

  /// Removes the files of data kept without an account (see [adoptLocal]).
  static Future<void> removeLocal(Directory folder) async {
    for (final phone in [false, true]) {
      final file = fileIn(folder, ztLocalOwnerId, phone: phone);
      try {
        if (_exists(file)) await file.delete();
      } on FileSystemException {
        // Left for the next move.
      }
    }
  }

  static const _prefix = 'zt_privacy_tracker_scans_';
  static const _suffix = '.sealed';
  static const _phoneSuffix = '.phone.sealed';
  static const _purpose = 'zt/privacy/tracker-scans/v1';
  static const _phonePurpose = 'zt/privacy/tracker-scans/phone/v1';
  static final _aad = utf8.encode(_purpose);

  final File file;
  final Uint8List _key;
  bool _closed = false;

  @override
  Future<ScanMemory?> load() async {
    if (_closed) return null;
    final key = Uint8List.fromList(_key);
    try {
      if (!file.existsSync()) return null;
      final clear = await SealedBox.open(
        await file.readAsBytes(),
        key,
        aad: _aad,
      );
      return ScanMemory.fromJson(
        (jsonDecode(utf8.decode(clear)) as Map).cast<String, Object?>(),
      );
    } catch (_) {
      // A damaged file, or one in a shape this version does not know: it
      // is only a cache, so the apps are read again.
      return null;
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  @override
  Future<void> save(ScanMemory memory) async {
    if (_closed) return;
    // A copy, so that locking half way through does not seal the file with
    // a key that was just wiped.
    final key = Uint8List.fromList(_key);
    try {
      final sealed = await SealedBox.seal(
        utf8.encode(jsonEncode(memory.toJson())),
        key,
        aad: _aad,
      );
      // Written beside the file and moved over it, so a save cut short by
      // the app closing leaves the old file whole.
      final next = File('${file.path}.new');
      await next.writeAsBytes(sealed, flush: true);
      if (_closed) {
        // Closed meanwhile: the file may have moved to the other key.
        await next.delete();
        return;
      }
      await next.rename(file.path);
    } finally {
      key.fillRange(0, key.length, 0);
    }
  }

  /// Wipes the key from memory. Nothing is read or written after this.
  void close() {
    _closed = true;
    _key.fillRange(0, _key.length, 0);
  }
}

Map<String, List<String>> _lists(Object? json) => {
  for (final entry in ((json as Map?) ?? const {}).entries)
    entry.key as String: [
      for (final name in entry.value as List)
        if (name is String) name,
    ],
};
