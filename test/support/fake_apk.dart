import 'dart:async';

import 'package:zerotrust_privacy/apk/apk_source.dart';

/// Signing keys as SHA-256 fingerprints: 64 capital hex digits.
String key(String digit) => digit * 64;

/// The made-up file most tests check: Notes Plus, version 2.0, signed with
/// key A, asking for the camera and the internet.
ApkInfo apkInfo({
  String package = 'com.notesplus',
  String? label = 'Notes Plus',
  String? versionName = '2.0',
  int versionCode = 20,
  int targetSdk = 35,
  List<String> requested = const [
    'android.permission.CAMERA',
    'android.permission.INTERNET',
  ],
  List<ApkAccess> access = const [],
  Signers? signers = const Signers(current: ['A'], history: ['A']),
  InstalledVersion? installed,
}) => ApkInfo(
  package: package,
  label: label,
  versionName: versionName,
  versionCode: versionCode,
  targetSdk: targetSdk,
  requested: requested,
  access: access,
  signers: signers == null
      ? null
      : Signers(
          current: [for (final k in signers.current) key(k)],
          history: [for (final k in signers.history) key(k)],
          multiple: signers.multiple,
        ),
  installed: installed,
);

/// The same app as installed on the phone, signed with key A.
InstalledVersion installedVersion({
  String? versionName = '1.0',
  int versionCode = 10,
  List<String> requested = const ['android.permission.INTERNET'],
  List<String>? signers = const ['A'],
}) => InstalledVersion(
  label: 'Notes Plus',
  versionName: versionName,
  versionCode: versionCode,
  requested: requested,
  signers: signers == null
      ? null
      : Signers(
          current: [for (final k in signers) key(k)],
          history: [for (final k in signers) key(k)],
        ),
);

const apkFile = ApkFile(
  path: '/cache/apk-check/1.apk',
  name: 'notes-plus.apk',
  size: 12300000,
);

/// Stands in for Android's file picker, shares from other apps, and
/// Android's reading of the file.
class FakeApkSource implements ApkSource {
  /// What the picker answers; null is "closed without a file".
  ApkCopy? picked;
  int picks = 0;

  /// What Android says about each copy, by path. A path not here is a file
  /// that is not an app.
  final Map<String, ApkInfo> infos = {};
  final List<String> deleted = [];

  ApkCopy? _waiting;
  final _shared = StreamController<void>.broadcast();

  /// A file shared to the app from another app.
  void share(ApkCopy copy) {
    _waiting = copy;
    _shared.add(null);
  }

  /// A file shared before the app's screen was there to hear of it.
  set waiting(ApkCopy copy) => _waiting = copy;

  @override
  Stream<void> get shared => _shared.stream;

  /// When set, the picker answers only once this completes.
  Completer<ApkCopy?>? slowPick;

  @override
  Future<ApkCopy?> pick() async {
    picks++;
    final slow = slowPick;
    return slow == null ? picked : slow.future;
  }

  @override
  Future<ApkCopy?> takeShared() async {
    final copy = _waiting;
    _waiting = null;
    return copy;
  }

  @override
  Future<ApkInfo?> read(String path) async => infos[path];

  @override
  Future<void> delete(String path) async => deleted.add(path);
}
