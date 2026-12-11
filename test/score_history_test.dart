import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_privacy/daily/daily_check.dart';
import 'package:zerotrust_privacy/daily/daily_run.dart';
import 'package:zerotrust_privacy/history/score_history.dart';
import 'package:zerotrust_privacy/phone/phone_providers.dart';
import 'package:zerotrust_privacy/phone/phone_snapshot.dart';
import 'package:zerotrust_privacy/rules/score.dart';
import 'package:zerotrust_privacy/trackers/scan_cache.dart';
import 'package:zerotrust_privacy/trackers/tracker_providers.dart';
import 'package:zerotrust_privacy/ui/month_page.dart';
import 'package:zerotrust_privacy/ui/privacy_home.dart';
import 'package:zerotrust_privacy/ui/score_page.dart';

import 'support/app.dart';
import 'support/fake_phone.dart';

/// The findings of [pixelLikePhone], as ids.
const pixelFindings = [
  'accessibility:com.reader',
  'allFiles:com.files',
  'backgroundLocation:com.maps',
  'oldTarget:com.game',
  'notUpdated:com.game',
  'wirelessDebugging',
];

Future<PrivacyReport> reportOf(FakeProbe probe) async =>
    PrivacyReport(phone: await readPhone(probe), accepted: const {});

ScorePoint point(String day, int score, [List<String>? findings]) => ScorePoint(
  day: day,
  score: score,
  open: findings?.length ?? 0,
  findings: findings,
);

void main() {
  group('history', () {
    final now = DateTime(2026, 12, 6, 20);

    test('one point a day: a later look the same day replaces it', () async {
      final report = await reportOf(pixelLikePhone());
      var history = ScoreHistory.record(const [], report, now);
      history = ScoreHistory.record(
        [...history, point('2026-12-01', 90, const [])],
        report,
        now.add(const Duration(hours: 2)),
      );
      expect(history.map((p) => p.day), ['2026-12-01', '2026-12-06']);
      expect(history.last.score, report.score);
      expect(history.last.findings, isNotEmpty);
    });

    test(
      'keeps 400 days, and finding ids only where a report needs them',
      () async {
        final old = [
          point('2025-10-01', 50, ['a']), // over 400 days: gone
          point('2026-08-03', 60, ['b']), // first of August kept: keeps ids
          point('2026-08-20', 61, ['c']), // later in August: ids dropped
          point('2026-11-20', 70, ['d']), // recent: keeps ids
        ];
        final history = ScoreHistory.record(
          old,
          await reportOf(pixelLikePhone()),
          now,
        );
        expect(history.map((p) => p.day), [
          '2026-08-03',
          '2026-08-20',
          '2026-11-20',
          '2026-12-06',
        ]);
        expect(history[0].findings, ['b']);
        expect(history[1].findings, isNull);
        expect(history[2].findings, ['d']);
      },
    );

    test('the month: then and now, what went and what came', () async {
      final report = await reportOf(pixelLikePhone());
      expect(MonthReport.from(const [], report, now), isNull);
      final month = MonthReport.from(
        [
          point('2026-10-01', 40, ['old:one']), // before the month
          point('2026-11-10', 60, ['usbDebugging', 'allFiles:com.files']),
          point('2026-11-20', 70, ['allFiles:com.files']),
        ],
        report,
        now,
      )!;
      expect(month.start.day, '2026-11-10');
      expect(month.fixed, ['usbDebugging']);
      expect(month.added, contains('wirelessDebugging'));
      expect(month.added, isNot(contains('allFiles:com.files')));
      expect(month.change, report.score - 60);
      expect(month.points.map((p) => p.day), [
        '2026-11-10',
        '2026-11-20',
        '2026-12-06',
      ]);
    });

    test('with only older history, the newest earlier day is used', () async {
      final month = MonthReport.from(
        [point('2026-09-01', 50, const [])],
        await reportOf(pixelLikePhone()),
        now,
      )!;
      expect(month.start.day, '2026-09-01');
    });
  });

  group('screens', () {
    late World world;
    setUp(() => world = World());

    testWidgets('opening the app notes today in the history on the phone', (
      tester,
    ) async {
      await show(tester, const PrivacyHome(), world);
      await tester.pumpAndSettle();
      final kept = world.scans.kept!.history;
      expect(kept, hasLength(1));
      expect(kept.single.findings, containsAll(pixelFindings));
      expect(kept.single.score, lessThan(100));
    });

    testWidgets('the score page shows the line, and opens the month', (
      tester,
    ) async {
      world.scans.kept = ScanMemory(
        listVersion: someTrackers().version,
        history: [
          point(dayOf(DateTime.now().subtract(const Duration(days: 20))), 60, [
            'usbDebugging',
          ]),
          point(dayOf(DateTime.now().subtract(const Duration(days: 10))), 70, [
            'usbDebugging',
          ]),
        ],
      );
      await show(tester, const ScorePage(), world);
      expect(byKey('score-history'), findsOneWidget);
      expect(byKey('score-history-empty'), findsNothing);
      await tester.tap(byKey('score-month'));
      await tester.pumpAndSettle();
      expect(find.byType(MonthPage), findsOneWidget);
      expect(byKey('month-fixed-usbDebugging'), findsOneWidget);
      // Named the way the score page names it, never by its id.
      expect(find.text('USB debugging'), findsOneWidget);
      expect(find.text('usbDebugging'), findsNothing);
      expect(byKey('month-added-wirelessDebugging'), findsOneWidget);
      expect(
        find.textContaining('Location all the time: Maps'),
        findsOneWidget,
      );
      // Then, the chart, what went, what came, then the rest.
      final order = [
        'month-score',
        'month-chart',
        'month-fixed-usbDebugging',
        'month-added-wirelessDebugging',
        'month-changes',
        'month-reminder',
        'month-phone-only',
      ];
      var top = 0.0;
      for (final key in order) {
        final rect = tester.getRect(byKey(key));
        expect(rect.top, greaterThanOrEqualTo(top), reason: key);
        top = rect.top;
      }
    });

    testWidgets('a first day says the line starts tomorrow', (tester) async {
      await show(tester, const ScorePage(), world);
      expect(byKey('score-history-empty'), findsOneWidget);
      await tester.tap(byKey('score-month'));
      await tester.pumpAndSettle();
      expect(byKey('month-none'), findsOneWidget);
    });

    testWidgets('the reminder needs the daily check, then is kept', (
      tester,
    ) async {
      await show(tester, const MonthPage(), world);
      final off = tester.widget<SwitchListTile>(byKey('month-reminder'));
      expect(off.onChanged, isNull);
      expect(
        find.text('Needs the daily check, under What changed.'),
        findsOneWidget,
      );
    });

    testWidgets('with the daily check on, the reminder can be switched on', (
      tester,
    ) async {
      world.preferences.values[DailyCheckStore.user] = 'user-1';
      await show(tester, const MonthPage(), world);
      await tester.tap(byKey('month-reminder'));
      await tester.pumpAndSettle();
      expect(await CheckupReminder.isOn(world.preferences), isTrue);
      expect(
        tester.widget<SwitchListTile>(byKey('month-reminder')).value,
        isTrue,
      );
    });

    testWidgets('fits a small phone in Hebrew', (tester) async {
      world.scans.kept = ScanMemory(
        listVersion: someTrackers().version,
        history: [
          point(dayOf(DateTime.now().subtract(const Duration(days: 5))), 60, [
            'usbDebugging',
          ]),
        ],
      );
      await show(
        tester,
        const MonthPage(),
        world,
        size: smallPhone,
        locale: hebrew,
      );
      expect(tester.takeException(), isNull);
      for (final key in ['month-score', 'month-chart', 'month-reminder']) {
        final rect = tester.getRect(byKey(key));
        expect(rect.left, greaterThanOrEqualTo(0), reason: key);
        expect(rect.right, lessThanOrEqualTo(smallPhone.width), reason: key);
      }
    });
  });

  group('monthly reminder', () {
    late Directory folder;
    late InMemoryPreferencesStore store;
    late FakeDailyHost host;
    final start = DateTime(2026, 11, 1, 3);

    setUp(() {
      folder = Directory.systemTemp.createTempSync('zt_checkup');
      store = InMemoryPreferencesStore();
      host = FakeDailyHost();
    });
    tearDown(() => folder.deleteSync(recursive: true));

    Future<DailyOutcome> run(DateTime at) => runDailyCheck(
      store: store,
      host: host,
      folder: () async => folder,
      clock: () => at,
      overrides: [
        deviceProbeProvider.overrideWithValue(
          FakeProbe()
            ..installed = []
            ..values = facts(goodFacts())
            ..lists = const {},
        ),
        trackerListProvider.overrideWith((ref) async => someTrackers()),
        trackerScannerProvider.overrideWithValue(InstantScanner()),
      ],
    );

    test(
      'comes a month after it was switched on, then a month later',
      () async {
        await DailyCheckStore.keyOf(store, create: true);
        await store.write(DailyCheckStore.user, 'user-1');
        await CheckupReminder.set(store, true, start);

        expect(
          await run(start.add(const Duration(days: 1))),
          DailyOutcome.nothingNew,
        );
        expect(
          await run(start.add(const Duration(days: 30))),
          DailyOutcome.reminded,
        );
        expect(host.notes, [
          (
            'Daily check',
            'Monthly privacy check-up',
            'A few minutes: what changed this month, and what to fix next.',
          ),
        ]);
        expect(
          await run(start.add(const Duration(days: 31))),
          DailyOutcome.nothingNew,
        );
        expect(
          await run(start.add(const Duration(days: 60))),
          DailyOutcome.reminded,
        );
      },
    );

    test('off, there is none', () async {
      await DailyCheckStore.keyOf(store, create: true);
      await store.write(DailyCheckStore.user, 'user-1');
      expect(
        await run(start.add(const Duration(days: 90))),
        DailyOutcome.nothingNew,
      );
      expect(host.notes, isEmpty);
    });
  });
}
