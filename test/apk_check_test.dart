import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/apk/apk_check.dart';
import 'package:zerotrust_privacy/apk/apk_source.dart';

import 'support/fake_apk.dart';

void main() {
  group('what Android says about a file', () {
    test('is read with the installed version', () {
      final info = ApkInfo.fromMap({
        'ok': true,
        'package': 'com.notesplus',
        'label': 'Notes Plus',
        'versionName': '2.0',
        'versionCode': 20,
        'minSdk': 28,
        'targetSdk': 35,
        'requested': ['android.permission.CAMERA'],
        'access': ['accessibility', 'somethingNew', 'vpn'],
        'icon': Uint8List.fromList([1, 2, 3]),
        'signers': [key('A')],
        'signerHistory': [key('B'), key('A')],
        'multipleSigners': false,
        'installed': true,
        'installedLabel': 'Notes Plus',
        'installedVersionName': '1.0',
        'installedVersionCode': 10,
        'installedRequested': ['android.permission.INTERNET'],
        'installedSigners': [key('B')],
        'installedSignerHistory': [key('B')],
        'installedMultipleSigners': false,
      })!;

      expect(info.name, 'Notes Plus');
      expect(info.versionCode, 20);
      expect(info.minSdk, 28);
      expect(info.requested, ['android.permission.CAMERA']);
      // An access this version does not know is left out, not a failure.
      expect(info.access, [ApkAccess.accessibility, ApkAccess.vpn]);
      expect(info.icon, [1, 2, 3]);
      expect(info.signers!.current, [key('A')]);
      expect(info.signers!.history, [key('B'), key('A')]);
      expect(info.installed!.versionCode, 10);
      expect(info.installed!.signers!.current, [key('B')]);
      // The maker moved from key B to key A: the same maker.
      expect(ApkCheck(info).keyMatch, KeyMatch.same);
    });

    test('a file that is not an app, or not installed', () {
      expect(ApkInfo.fromMap({'ok': false}), isNull);
      expect(ApkInfo.fromMap({'ok': true, 'package': ''}), isNull);

      final info = ApkInfo.fromMap({
        'ok': true,
        'package': 'com.x',
        'label': ' ',
        'installed': false,
      })!;
      expect(info.installed, isNull);
      expect(info.signers, isNull);
      // No name: the package name stands in.
      expect(info.name, 'com.x');
    });

    test('a copy, or why there is none', () {
      final made = ApkCopy.fromMap({
        'ok': true,
        'path': '/cache/apk-check/1.apk',
        'name': 'x.apk',
        'size': 42,
      });
      expect(made.file!.path, '/cache/apk-check/1.apk');
      expect(made.file!.size, 42);
      expect(made.error, isNull);
      expect(
        ApkCopy.fromMap({'ok': false, 'error': 'tooLarge'}).error,
        ApkCopyError.tooLarge,
      );
      expect(
        ApkCopy.fromMap({'ok': false, 'error': 'noPicker'}).error,
        ApkCopyError.noPicker,
      );
      expect(
        ApkCopy.fromMap({'ok': false, 'error': 'IOException: gone'}).error,
        ApkCopyError.unreadable,
      );
    });
  });

  group('signing keys', () {
    KeyMatch match({
      Signers? file = const Signers(current: ['A'], history: ['A']),
      List<String>? phone = const ['A'],
      bool installed = true,
    }) => ApkCheck(
      apkInfo(
        signers: file,
        installed: installed ? installedVersion(signers: phone) : null,
      ),
    ).keyMatch;

    test('compared only with an installed app', () {
      expect(match(installed: false), KeyMatch.notInstalled);
      expect(match(), KeyMatch.same);
      expect(match(phone: ['B']), KeyMatch.different);
    });

    test('a maker that moved to a new key is the same maker', () {
      // The file carries the record of the move from B to A.
      expect(
        match(
          file: const Signers(current: ['A'], history: ['B', 'A']),
          phone: ['B'],
        ),
        KeyMatch.same,
      );
    });

    test('without one of the two keys, nothing is said', () {
      expect(match(file: null), KeyMatch.unknown);
      expect(match(phone: null), KeyMatch.unknown);
    });

    test('several keys must be exactly the same ones', () {
      const both = Signers(
        current: ['A', 'B'],
        history: ['A', 'B'],
        multiple: true,
      );
      expect(match(file: both, phone: ['A', 'B']), KeyMatch.same);
      expect(match(file: both, phone: ['A']), KeyMatch.different);
    });
  });

  test('versions', () {
    VersionMatch versus(int code) => ApkCheck(
      apkInfo(versionCode: 20, installed: installedVersion(versionCode: code)),
    ).version;
    expect(ApkCheck(apkInfo()).version, VersionMatch.notInstalled);
    expect(versus(10), VersionMatch.newer);
    expect(versus(20), VersionMatch.same);
    expect(versus(30), VersionMatch.older);
  });

  test('the Android it was built for', () {
    ApkCheck built(int sdk) => ApkCheck(apkInfo(targetSdk: sdk));
    // Android 6: new phones refuse it.
    expect(built(23).refusedTarget, isTrue);
    expect(built(23).oldTarget, isFalse);
    // Android 7 to 10: installs, skips newer protections.
    expect(built(24).refusedTarget, isFalse);
    expect(built(24).oldTarget, isTrue);
    expect(built(29).oldTarget, isTrue);
    expect(built(30).oldTarget, isFalse);
    // Not known: nothing said.
    expect(built(0).refusedTarget, isFalse);
    expect(built(0).oldTarget, isFalse);
  });

  test('permissions the installed version does not ask for', () {
    expect(ApkCheck(apkInfo()).newPermissions, isEmpty);
    expect(ApkCheck(apkInfo(installed: installedVersion())).newPermissions, [
      'android.permission.CAMERA',
    ]);
  });
}
