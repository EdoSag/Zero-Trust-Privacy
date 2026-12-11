import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/apk/apk_source.dart';
import 'package:zerotrust_privacy/ui/apk_check_page.dart';
import 'package:zerotrust_privacy/ui/privacy_home.dart';

import 'support/app.dart';
import 'support/fake_apk.dart';
import 'support/fake_phone.dart';

double top(WidgetTester tester, String key) => tester.getRect(byKey(key)).top;

void main() {
  late World world;
  setUp(() => world = World());

  Future<void> openFromHome(WidgetTester tester, {Size size = pixel}) async {
    await show(tester, const PrivacyHome(), world, size: size);
    await tester.tap(byKey('home-apk'));
    await tester.pumpAndSettle();
  }

  group('the door on the dashboard', () {
    testWidgets('opens the file picker, then the check of the file', (
      tester,
    ) async {
      world.apks
        ..picked = const ApkCopy.made(apkFile)
        ..infos[apkFile.path] = apkInfo();
      await show(tester, const PrivacyHome(), world);

      // Between Breach watch and the checklist.
      expect(find.text('Check an APK'), findsOneWidget);
      expect(
        top(tester, 'home-apk'),
        greaterThan(tester.getRect(byKey('home-breaches')).bottom - 1),
      );
      expect(
        tester.getRect(byKey('home-apk')).bottom,
        lessThan(top(tester, 'home-checklist') + 1),
      );

      await tester.tap(byKey('home-apk'));
      await tester.pumpAndSettle();
      expect(world.apks.picks, 1);
      expect(find.byType(ApkCheckPage), findsOneWidget);
      expect(find.text('Notes Plus'), findsOneWidget);
    });

    testWidgets('the app stays unlocked while the picker shows', (
      tester,
    ) async {
      var inside = false;
      final picksInside = <bool>[];
      world
        ..hold = (wait) async {
          inside = true;
          await wait();
          inside = false;
        }
        ..apks.picked = const ApkCopy.made(apkFile)
        ..apks.infos[apkFile.path] = apkInfo();
      await show(tester, const PrivacyHome(), world);
      world.apks.slowPick = Completer();
      await tester.tap(byKey('home-apk'));
      await tester.pump();
      picksInside.add(inside);
      world.apks.slowPick!.complete(const ApkCopy.made(apkFile));
      await tester.pumpAndSettle();
      expect(picksInside, [true]);
      expect(inside, isFalse);
      expect(find.byType(ApkCheckPage), findsOneWidget);
    });

    testWidgets('a file picked after the screen is gone is deleted', (
      tester,
    ) async {
      world.apks.slowPick = Completer();
      await show(tester, const PrivacyHome(), world);
      await tester.tap(byKey('home-apk'));
      await tester.pump();

      // The app locked meanwhile: the dashboard is gone.
      await tester.pumpWidget(const SizedBox());
      world.apks.slowPick!.complete(const ApkCopy.made(apkFile));
      await tester.pumpAndSettle();
      expect(world.apks.deleted, [apkFile.path]);
    });

    testWidgets('a picker closed without a file opens nothing', (tester) async {
      await openFromHome(tester);
      expect(world.apks.picks, 1);
      expect(find.byType(ApkCheckPage), findsNothing);
    });

    testWidgets('a file too large is not copied, and says so', (tester) async {
      world.apks.picked = const ApkCopy.failed(ApkCopyError.tooLarge);
      await openFromHome(tester);
      expect(find.byType(ApkCheckPage), findsNothing);
      expect(find.text('This file is too large to be an app.'), findsOne);
    });
  });

  group('a file shared from another app', () {
    testWidgets('waiting when the app opens is shown at once', (tester) async {
      world.apks
        ..waiting = const ApkCopy.made(apkFile)
        ..infos[apkFile.path] = apkInfo();
      await show(tester, const PrivacyHome(), world);
      expect(find.byType(ApkCheckPage), findsOneWidget);
    });

    testWidgets('while the app is open is shown too', (tester) async {
      world.apks.infos[apkFile.path] = apkInfo();
      await show(tester, const PrivacyHome(), world);
      expect(find.byType(ApkCheckPage), findsNothing);

      world.apks.share(const ApkCopy.made(apkFile));
      await tester.pumpAndSettle();
      expect(find.byType(ApkCheckPage), findsOneWidget);
    });
  });

  group('the check of a file', () {
    testWidgets('a new app: nothing installed to compare with', (tester) async {
      world.apks.infos[apkFile.path] = apkInfo();
      await show(tester, const ApkCheckPage(file: apkFile), world);

      expect(find.text('Notes Plus'), findsOneWidget);
      expect(find.text('com.notesplus'), findsOneWidget);
      expect(
        tester.widget<Text>(byKey('apk-version')).data,
        'Version \u20662.0\u2069',
      );
      expect(
        tester.widget<Text>(byKey('apk-file')).data,
        'File: \u2066notes-plus.apk\u2069, \u206612 MB\u2069',
      );
      expect(find.text('Not installed on this phone.'), findsOneWidget);
      // The tracker scan ran on the copy, under the app's own name.
      expect(world.scanner is InstantScanner, isTrue);
      expect((world.scanner as InstantScanner).scanned, ['com.notesplus']);
      expect(byKey('apk-no-trackers'), findsOneWidget);
      // Camera has a plain name; the internet is only in the full list.
      expect(find.text('Camera'), findsOneWidget);
      expect(find.text('All 2 by Android\'s names'), findsOneWidget);
      expect(find.text('android.permission.INTERNET'), findsNothing);
      await tester.tap(byKey('apk-all-permissions'));
      await tester.pumpAndSettle();
      expect(find.text('android.permission.INTERNET'), findsOneWidget);

      // Nothing about it to point out.
      expect(byKey('apk-nothing'), findsOneWidget);
      expect(
        tester.widget<SelectableText>(byKey('apk-fingerprint-0')).data,
        List.filled(32, 'AA').join(':'),
      );
      expect(byKey('apk-phone-only'), findsOneWidget);
      expect(
        top(tester, 'apk-phone-only'),
        greaterThan(top(tester, 'apk-fingerprint-0')),
      );
    });

    testWidgets('an update from someone else, older, asking for more', (
      tester,
    ) async {
      world.apks.infos[apkFile.path] = apkInfo(
        versionName: '0.9',
        versionCode: 9,
        targetSdk: 26,
        access: const [ApkAccess.accessibility, ApkAccess.keyboard],
        installed: installedVersion(signers: ['B']),
      );
      world.found['com.notesplus'] = ['Ad Network', 'Crash Catcher'];
      await show(tester, const ApkCheckPage(file: apkFile), world);

      // What to know, the most serious first, all above the comparison.
      const notes = [
        'apk-different-key',
        'apk-older',
        'apk-old-target',
        'apk-access-accessibility',
        'apk-access-keyboard',
        'apk-new-permissions',
        'apk-trackers',
        'apk-installed-version',
        'apk-installed-key',
        'apk-installed-permissions',
      ];
      var last = 0.0;
      for (final note in notes) {
        final y = top(tester, note);
        expect(y, greaterThan(last), reason: note);
        last = y;
      }
      expect(byKey('apk-nothing'), findsNothing);
      expect(
        find.text('Signed with another key than the installed app'),
        findsOne,
      );
      expect(find.text('Older than the installed version'), findsOne);
      expect(find.text('Built for Android 8'), findsOne);
      expect(find.text('Can ask to be an accessibility service'), findsOne);
      expect(find.text('Can be used as a keyboard'), findsOne);
      expect(find.text('New: Camera'), findsOne);
      expect(find.text('Code from 2 trackers'), findsOne);
      expect(
        find.text('Installed: version 1.0. This file is an older version.'),
        findsOne,
      );
      expect(
        find.text('Asks for 1 permission the installed version does not.'),
        findsOne,
      );
      // The kits found, by name, in the tracker part.
      expect(byKey('apk-tracker-11'), findsOneWidget);
      expect(byKey('apk-tracker-13'), findsOneWidget);
      expect(top(tester, 'apk-tracker-11'), greaterThan(last));
    });

    testWidgets('the same maker, newer, nothing new', (tester) async {
      world.apks.infos[apkFile.path] = apkInfo(
        requested: const ['android.permission.INTERNET'],
        installed: installedVersion(),
      );
      await show(tester, const ApkCheckPage(file: apkFile), world);

      expect(
        find.text('Installed: version 1.0. This file is a newer version.'),
        findsOne,
      );
      expect(
        find.text(
          'Signed with the same key as the installed app, so it comes from '
          'the same maker.',
        ),
        findsOne,
      );
      expect(
        find.text('Asks for no permission the installed version does not.'),
        findsOne,
      );
      expect(byKey('apk-nothing'), findsOneWidget);
    });

    testWidgets('a file that is not an app', (tester) async {
      await show(tester, const ApkCheckPage(file: apkFile), world);
      expect(byKey('apk-not-an-app'), findsOneWidget);
      expect((world.scanner as InstantScanner).scanned, isEmpty);
    });

    testWidgets('code that cannot be read is "not known", never "none"', (
      tester,
    ) async {
      world.apks.infos[apkFile.path] = apkInfo();
      (world.scanner as InstantScanner).unreadable.add('com.notesplus');
      await show(tester, const ApkCheckPage(file: apkFile), world);
      expect(byKey('apk-unreadable'), findsOneWidget);
      expect(byKey('apk-no-trackers'), findsNothing);
    });

    testWidgets('the copy is deleted when the page closes', (tester) async {
      world.apks
        ..picked = const ApkCopy.made(apkFile)
        ..infos[apkFile.path] = apkInfo();
      await openFromHome(tester);
      expect(world.apks.deleted, isEmpty);

      await tester.tap(find.byType(BackButton).last);
      await tester.pumpAndSettle();
      expect(find.byType(ApkCheckPage), findsNothing);
      expect(world.apks.deleted, [apkFile.path]);
    });

    testWidgets('the fingerprint can be copied', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      world.apks.infos[apkFile.path] = apkInfo();
      await show(tester, const ApkCheckPage(file: apkFile), world);

      await tester.tap(byKey('apk-copy-0'));
      await tester.pumpAndSettle();
      expect(copied, List.filled(32, 'AA').join(':'));
      expect(find.text('Fingerprint copied'), findsOneWidget);
    });

    testWidgets('in Hebrew on a small phone, everything fits', (tester) async {
      world.apks.infos[apkFile.path] = apkInfo(
        installed: installedVersion(signers: ['B']),
        access: const [ApkAccess.vpn],
      );
      world.found['com.notesplus'] = ['Ad Network'];
      await show(
        tester,
        const ApkCheckPage(file: apkFile),
        world,
        size: smallPhone,
        locale: hebrew,
      );

      expect(find.text('בדיקת APK'), findsOneWidget);
      expect(find.text('חתום במפתח אחר מזה של האפליקציה המותקנת'), findsOne);
      expect(find.text('יכולה לפעול כ-VPN'), findsOne);
      // The fingerprint and the package name read left to right.
      expect(
        tester.widget<SelectableText>(byKey('apk-fingerprint-0')).textDirection,
        TextDirection.ltr,
      );
      final copy = tester.getRect(byKey('apk-copy-0'));
      expect(copy.left, greaterThanOrEqualTo(0));
      expect(copy.right, lessThanOrEqualTo(smallPhone.width));
      expect(tester.takeException(), isNull);
    });
  });
}
