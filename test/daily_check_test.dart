import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_privacy/daily/daily_check.dart';
import 'package:zerotrust_privacy/daily/daily_run.dart';
import 'package:zerotrust_privacy/phone/phone_providers.dart';
import 'package:zerotrust_privacy/rules/checklist.dart';
import 'package:zerotrust_privacy/trackers/changes.dart';
import 'package:zerotrust_privacy/trackers/scan_cache.dart';
import 'package:zerotrust_privacy/trackers/tracker_providers.dart';
import 'package:zerotrust_privacy/trackers/tracker_results.dart';
import 'package:zerotrust_privacy/ui/changes_page.dart';

import 'support/app.dart';
import 'support/fake_phone.dart';

Uint8List filled(int value) => Uint8List(32)..fillRange(0, 32, value);

String nameOf(FileSystemEntity entity) => entity.uri.pathSegments.last;

void main() {
  group('the switch on What changed', () {
    late World world;
    setUp(() => world = World());

    testWidgets('is off at first, under the explanation and above the '
        'list', (tester) async {
      await show(tester, const ChangesPage(), world);
      final tile = tester.widget<SwitchListTile>(byKey('changes-daily'));
      expect(tile.value, isFalse);
      expect(find.text('Check every day'), findsOneWidget);
      expect(
        tester.getRect(byKey('changes-daily')).top,
        greaterThanOrEqualTo(tester.getRect(byKey('changes-intro')).bottom),
      );
      expect(
        tester.getRect(byKey('changes-none')).top,
        greaterThanOrEqualTo(tester.getRect(byKey('changes-daily')).bottom),
      );
      expect(world.daily.scheduled, isFalse);
      expect(byKey('changes-daily-quiet'), findsNothing);
    });

    testWidgets('switched on: kept for this account, scheduled, and '
        'notifications asked for; switched off again', (tester) async {
      var inside = false;
      final askedInside = <bool>[];
      world.hold = (wait) async {
        inside = true;
        await wait();
        inside = false;
      };
      world.daily.onAsk = () => askedInside.add(inside);
      await show(tester, const ChangesPage(), world);

      await tester.tap(byKey('changes-daily'));
      await tester.pumpAndSettle();
      expect(world.preferences.values[DailyCheckStore.user], 'user-1');
      final key = world.preferences.values[DailyCheckStore.phoneKey]!;
      expect(base64Decode(key), hasLength(32));
      expect(world.daily.scheduled, isTrue);
      expect(world.daily.asked, 1);
      // Android's question came while the app was kept unlocked.
      expect(askedInside, [true]);
      expect(
        tester.widget<SwitchListTile>(byKey('changes-daily')).value,
        isTrue,
      );

      await tester.tap(byKey('changes-daily'));
      await tester.pumpAndSettle();
      expect(world.preferences.values[DailyCheckStore.user], '');
      expect(world.daily.scheduled, isFalse);
      expect(
        tester.widget<SwitchListTile>(byKey('changes-daily')).value,
        isFalse,
      );
      // The key stays: the results it sealed are moved back with it.
      expect(world.preferences.values[DailyCheckStore.phoneKey], key);
    });

    testWidgets('without notifications says so, and opens the app\'s own '
        'notification settings', (tester) async {
      world.daily.answer = false;
      await show(tester, const ChangesPage(), world);
      await tester.tap(byKey('changes-daily'));
      await tester.pumpAndSettle();

      expect(
        find.text(
          'Notifications are off for ZT Privacy, so the daily check fills '
          'in this list without telling.',
        ),
        findsOneWidget,
      );
      expect(
        tester.getRect(byKey('changes-daily-quiet')).top,
        greaterThanOrEqualTo(tester.getRect(byKey('changes-daily')).bottom),
      );
      await tester.tap(byKey('changes-daily-allow'));
      await tester.pumpAndSettle();
      expect(world.probe.opened, [Screens.appNotifications]);
    });

    testWidgets('already on: scheduled again, as Android may have forgotten '
        'it', (tester) async {
      world.preferences.values[DailyCheckStore.user] = 'user-1';
      world.daily.allowed = false;
      await show(tester, const ChangesPage(), world);
      expect(
        tester.widget<SwitchListTile>(byKey('changes-daily')).value,
        isTrue,
      );
      expect(world.daily.scheduled, isTrue);
      expect(world.daily.asked, 0);
      expect(byKey('changes-daily-quiet'), findsOneWidget);
    });

    testWidgets('switched on by another account: off, and its check '
        'stopped', (tester) async {
      world.preferences.values[DailyCheckStore.user] = 'user-2';
      world.daily.scheduled = true;
      await show(tester, const ChangesPage(), world);
      expect(
        tester.widget<SwitchListTile>(byKey('changes-daily')).value,
        isFalse,
      );
      expect(world.daily.scheduled, isFalse);
      expect(world.preferences.values[DailyCheckStore.user], '');
    });

    testWidgets('in Hebrew on a small phone with large text, everything '
        'fits', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      world.preferences.values[DailyCheckStore.user] = 'user-1';
      world.daily.allowed = false;
      await show(
        tester,
        const ChangesPage(),
        world,
        size: smallPhone,
        locale: hebrew,
      );
      expect(find.text('בדיקה בכל יום'), findsOneWidget);
      expect(find.text('הפעלת התראות'), findsOneWidget);
      final allow = tester.getRect(byKey('changes-daily-allow'));
      expect(allow.left, greaterThanOrEqualTo(0));
      expect(allow.right, lessThanOrEqualTo(smallPhone.width));
      expect(tester.takeException(), isNull);
    });
  });

  group('the results file', () {
    late Directory folder;
    setUp(() => folder = Directory.systemTemp.createTempSync('zt_daily'));
    tearDown(() => folder.deleteSync(recursive: true));

    ScanMemory memory() => ScanMemory(listVersion: 'v', seenAt: 3)
      ..apps['com.maps'] = const AppTrackers(lastUpdate: 1, trackerIds: [7]);

    Future<SealedFileScanCache> open({bool daily = false, int phone = 2}) =>
        SealedFileScanCache.openFor(
          folder: folder,
          userId: 'user-1',
          accountKey: filled(1),
          phoneKey: filled(phone),
          daily: daily,
        );

    test('moves to the phone\'s key when the daily check is switched on, '
        'and back when it is switched off', () async {
      final account = await SealedFileScanCache.openFor(
        folder: folder,
        userId: 'user-1',
        accountKey: filled(1),
      );
      await account.save(memory());
      account.close();

      final phone = await open(daily: true);
      expect(phone.file.path, endsWith('user-1.phone.sealed'));
      expect(folder.listSync().map(nameOf), [
        'zt_privacy_tracker_scans_user-1.phone.sealed',
      ]);
      final moved = (await phone.load())!;
      expect(moved.apps['com.maps']!.trackerIds, [7]);
      expect(moved.seenAt, 3);
      phone.close();

      final back = await open();
      expect(folder.listSync().map(nameOf), [
        'zt_privacy_tracker_scans_user-1.sealed',
      ]);
      expect((await back.load())!.apps['com.maps']!.trackerIds, [7]);
    });

    test('a file of another account is removed, either way', () async {
      File(
        '${folder.path}/zt_privacy_tracker_scans_user-2.phone.sealed',
      ).writeAsStringSync('x');
      File(
        '${folder.path}/zt_privacy_tracker_scans_user-3.sealed',
      ).writeAsStringSync('x');
      await open(daily: true);
      expect(folder.listSync().map(nameOf), isEmpty);
    });

    test('the phone\'s key seals differently from the account\'s', () async {
      final phone = await open(daily: true);
      await phone.save(memory());
      phone.close();
      // Read with the account's key instead: nothing.
      final wrong = SealedFileScanCache(
        SealedFileScanCache.fileIn(folder, 'user-1', phone: true),
        await SealedFileScanCache.keyFrom(filled(2)),
      );
      expect(await wrong.load(), isNull);
    });

    test('a save that ends after the file was closed writes nothing', () async {
      final cache = await open();
      final saving = cache.save(memory());
      cache.close();
      await saving;
      expect(folder.listSync().map(nameOf), isEmpty);
    });
  });

  group('the daily run', () {
    late Directory folder;
    late InMemoryPreferencesStore store;
    late FakeDailyHost host;
    late FakeProbe probe;
    late InstantScanner scanner;
    var clock = 1000;
    final maps = userApp('com.maps', 'Maps');
    final game = userApp('com.secret.game', 'Secret Game', uid: 10140);

    setUp(() {
      folder = Directory.systemTemp.createTempSync('zt_daily_run');
      store = InMemoryPreferencesStore();
      host = FakeDailyHost();
      probe = FakeProbe()
        ..installed = [maps]
        ..values = facts(goodFacts())
        ..lists = const {};
      scanner = InstantScanner();
    });
    tearDown(() => folder.deleteSync(recursive: true));

    Future<DailyOutcome> run({Locale? phoneLocale}) => runDailyCheck(
      store: store,
      host: host,
      folder: () async => folder,
      phoneLocale: phoneLocale,
      overrides: [
        deviceProbeProvider.overrideWithValue(probe),
        trackerListProvider.overrideWith((ref) async => someTrackers()),
        trackerScannerProvider.overrideWithValue(scanner),
        scanClockProvider.overrideWithValue(
          () => DateTime.fromMillisecondsSinceEpoch(clock += 1000),
        ),
      ],
    );

    Future<void> switchOn() async {
      await DailyCheckStore.keyOf(store, create: true);
      await store.write(DailyCheckStore.user, 'user-1');
    }

    test('off, it reads nothing and says nothing', () async {
      expect(await run(), DailyOutcome.off);
      expect(scanner.scanned, isEmpty);
      expect(folder.listSync(), isEmpty);
      expect(host.notes, isEmpty);
    });

    test('tells how many changes are new, never which apps', () async {
      await switchOn();
      // The first run is the starting point.
      expect(await run(), DailyOutcome.nothingNew);
      expect(scanner.scanned, ['com.maps']);

      scanner.found = {
        'com.secret.game': ['Ad Network'],
      };
      probe.installed = [maps, game];
      expect(await run(), DailyOutcome.told);
      // Only the new app was read.
      expect(scanner.scanned, ['com.maps', 'com.secret.game']);
      expect(host.notes, [
        ('Daily check', 'What changed', '1 new change since you last looked'),
      ]);

      // Nothing more: no second notification.
      expect(await run(), DailyOutcome.nothingNew);
      expect(host.notes, hasLength(1));

      // What it found is in the file the app opens while the check is on.
      final key = (await DailyCheckStore.keyOf(store))!;
      final kept = (await SealedFileScanCache(
        SealedFileScanCache.fileIn(folder, 'user-1', phone: true),
        await SealedFileScanCache.phoneKeyFrom(key),
      ).load())!;
      expect(kept.unseen, 1);
      expect(kept.changes.single.package, 'com.secret.game');
      expect(
        host.notes.single.$3.contains('Secret') ||
            host.notes.single.$3.contains('com.'),
        isFalse,
      );
    });

    test('counts what is new since the list was last opened', () async {
      await switchOn();
      await run();
      scanner.found = {
        'com.secret.game': ['Ad Network'],
      };
      probe.installed = [maps, game];
      await run();
      final other = userApp('com.other', 'Other', uid: 10141);
      scanner.found['com.other'] = ['App Stats'];
      probe.installed = [maps, game, other];
      await run();
      expect(host.notes.last.$3, '2 new changes since you last looked');
    });

    test('with two hundred changes unread, a new one is still told', () async {
      await switchOn();
      await run();
      // Two hundred unread changes are kept, the most there can be.
      final key = (await DailyCheckStore.keyOf(store))!;
      final file = SealedFileScanCache(
        SealedFileScanCache.fileIn(folder, 'user-1', phone: true),
        await SealedFileScanCache.phoneKeyFrom(key),
      );
      final kept = (await file.load())!;
      for (var i = 0; i < 200; i++) {
        kept.addChange(
          Change(
            at: 10 + i,
            kind: ChangeKind.permissionsAdded,
            package: 'com.maps',
            label: 'Maps',
            permissions: const [fineLocation],
          ),
        );
      }
      await file.save(kept);

      scanner.found = {
        'com.secret.game': ['Ad Network'],
      };
      probe.installed = [maps, game];
      expect(await run(), DailyOutcome.told);
      expect(host.notes.last.$3, '200 new changes since you last looked');
    });

    test('stops when the app is opened, keeping what it read', () async {
      await switchOn();
      await run();
      probe.installed = [maps, game];
      final slow = FakeScanner();
      // Asked once the new app is being read.
      host.stopWhen = () => slow.controller != null;
      final outcome = runDailyCheck(
        store: store,
        host: host,
        folder: () async => folder,
        overrides: [
          deviceProbeProvider.overrideWithValue(probe),
          trackerListProvider.overrideWith((ref) async => someTrackers()),
          trackerScannerProvider.overrideWithValue(slow),
        ],
      );
      expect(await outcome, DailyOutcome.stopped);
      expect(host.notes, isEmpty);
      // The scan was cut, not left running.
      expect(slow.targets.single.package, 'com.secret.game');
      expect(slow.cancelled, isTrue);
    });

    test('in the language picked in the app, or the phone\'s', () async {
      await switchOn();
      await run();
      await store.write('language', 'he');
      scanner.found = {
        'com.secret.game': ['Ad Network'],
      };
      probe.installed = [maps, game];
      await run();
      expect(host.notes.last.$1, 'בדיקה יומית');
      expect(host.notes.last.$2, 'מה השתנה');

      await store.write('language', 'phone');
      probe.installed = [maps, game, userApp('com.x', 'X', uid: 10142)];
      scanner.found['com.x'] = ['App Stats'];
      await run(phoneLocale: const Locale('en'));
      expect(host.notes.last.$1, 'Daily check');
    });
  });
}
