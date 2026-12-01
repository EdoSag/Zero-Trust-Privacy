import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A copy of an APK file, made in the app's own folder so that it can be
/// read. Deleted when the page that shows it closes.
class ApkFile {
  const ApkFile({required this.path, required this.size, this.name});

  final String path;

  /// The file's name where it came from (`app-release.apk`), when known.
  final String? name;

  /// Bytes.
  final int size;
}

/// Why a file could not be copied.
enum ApkCopyError {
  /// Larger than any phone app: not copied.
  tooLarge,

  /// The phone has no file picker to open.
  noPicker,

  /// Anything else: the file could not be read.
  unreadable,
}

/// The answer to "copy this file": the copy, or why there is none.
class ApkCopy {
  const ApkCopy.made(ApkFile this.file) : error = null;
  const ApkCopy.failed(ApkCopyError this.error) : file = null;

  factory ApkCopy.fromMap(Map<Object?, Object?> map) {
    final path = map['path'];
    if (map['ok'] == true && path is String) {
      return ApkCopy.made(
        ApkFile(
          path: path,
          name: map['name'] as String?,
          size: (map['size'] as num?)?.toInt() ?? 0,
        ),
      );
    }
    return ApkCopy.failed(switch (map['error']) {
      'tooLarge' => ApkCopyError.tooLarge,
      'noPicker' => ApkCopyError.noPicker,
      _ => ApkCopyError.unreadable,
    });
  }

  final ApkFile? file;
  final ApkCopyError? error;
}

/// One way of signing: the keys an app is signed with now, and every key it
/// has moved through since its first version, as SHA-256 fingerprints in
/// capital hex.
class Signers {
  const Signers({
    required this.current,
    required this.history,
    this.multiple = false,
  });

  /// Null when Android gave no signing details.
  static Signers? fromMap(Map<Object?, Object?> map, String prefix) {
    String key(String name) => prefix.isEmpty
        ? name
        : '$prefix${name[0].toUpperCase()}${name.substring(1)}';
    final current = map[key('signers')];
    if (current is! List || current.isEmpty) return null;
    final history = map[key('signerHistory')];
    return Signers(
      current: current.cast<String>(),
      history: history is List && history.isNotEmpty
          ? history.cast<String>()
          : current.cast<String>(),
      multiple: map[key('multipleSigners')] == true,
    );
  }

  final List<String> current;

  /// Includes [current]. The same as [current] for an app signed by more
  /// than one key, where Android allows no moving.
  final List<String> history;
  final bool multiple;
}

/// The version of the same app that is installed on the phone.
class InstalledVersion {
  const InstalledVersion({
    required this.versionCode,
    this.label,
    this.versionName,
    this.requested = const [],
    this.signers,
  });

  final String? label;
  final String? versionName;
  final int versionCode;
  final List<String> requested;
  final Signers? signers;
}

/// What Android says about an APK file that is not installed.
class ApkInfo {
  const ApkInfo({
    required this.package,
    required this.versionCode,
    this.label,
    this.versionName,
    this.minSdk = 0,
    this.targetSdk = 0,
    this.requested = const [],
    this.access = const [],
    this.icon,
    this.signers,
    this.installed,
  });

  /// Null when Android could not read the file as an app.
  static ApkInfo? fromMap(Map<Object?, Object?> map) {
    final package = map['package'];
    if (map['ok'] != true || package is! String || package.isEmpty) {
      return null;
    }
    return ApkInfo(
      package: package,
      label: _text(map['label']),
      versionName: _text(map['versionName']),
      versionCode: (map['versionCode'] as num?)?.toInt() ?? 0,
      minSdk: (map['minSdk'] as num?)?.toInt() ?? 0,
      targetSdk: (map['targetSdk'] as num?)?.toInt() ?? 0,
      requested: _strings(map['requested']),
      access: [
        for (final name in _strings(map['access']))
          if (ApkAccess.values.where((a) => a.name == name).firstOrNull
              case final access?)
            access,
      ],
      icon: map['icon'] as Uint8List?,
      signers: Signers.fromMap(map, ''),
      installed: map['installed'] == true
          ? InstalledVersion(
              label: _text(map['installedLabel']),
              versionName: _text(map['installedVersionName']),
              versionCode: (map['installedVersionCode'] as num?)?.toInt() ?? 0,
              requested: _strings(map['installedRequested']),
              signers: Signers.fromMap(map, 'installed'),
            )
          : null,
    );
  }

  final String package;

  /// The app's name as it would show on the phone.
  final String? label;
  final String? versionName;
  final int versionCode;
  final int minSdk;
  final int targetSdk;

  /// Every permission the app asks for.
  final List<String> requested;

  /// Strong access it is built to ask for.
  final List<ApkAccess> access;

  /// The app's icon as a PNG.
  final Uint8List? icon;

  /// Null when Android gave no signing details.
  final Signers? signers;

  /// Null when no app of this name is installed.
  final InstalledVersion? installed;

  String get name => label == null || label!.isEmpty ? package : label!;
}

/// Strong access an app can only use once the user switches it on in
/// Settings, and that an APK shows it is built to ask for.
enum ApkAccess { accessibility, notificationAccess, deviceAdmin, keyboard, vpn }

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;

List<String> _strings(Object? value) =>
    value is List ? [for (final item in value) '$item'] : const [];

/// Where APK files come from: Android's file picker, or a share from
/// another app. The real one talks to ApkReader.kt; tests use a made-up one.
abstract class ApkSource {
  /// Opens the file picker. Null when the user closed it without a file.
  Future<ApkCopy?> pick();

  /// A file shared to the app that is still waiting, taken once.
  Future<ApkCopy?> takeShared();

  /// Fires when a file is shared while the app is open.
  Stream<void> get shared;

  /// Null when the file is not an app Android can read.
  Future<ApkInfo?> read(String path);

  Future<void> delete(String path);
}

class ChannelApkSource implements ApkSource {
  ChannelApkSource() {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'shared') _shared.add(null);
    });
  }

  static const _channel = MethodChannel('zt_privacy/apk');
  final _shared = StreamController<void>.broadcast();

  @override
  Stream<void> get shared => _shared.stream;

  @override
  Future<ApkCopy?> pick() => _copy('pick');

  @override
  Future<ApkCopy?> takeShared() => _copy('takeShared');

  Future<ApkCopy?> _copy(String method) async {
    final map = await _channel.invokeMapMethod<Object?, Object?>(method);
    return map == null ? null : ApkCopy.fromMap(map);
  }

  @override
  Future<ApkInfo?> read(String path) async {
    final map = await _channel.invokeMapMethod<Object?, Object?>('read', {
      'path': path,
    });
    return map == null ? null : ApkInfo.fromMap(map);
  }

  @override
  Future<void> delete(String path) =>
      _channel.invokeMethod<bool>('delete', {'path': path});
}

final apkSourceProvider = Provider<ApkSource>((ref) => ChannelApkSource());
