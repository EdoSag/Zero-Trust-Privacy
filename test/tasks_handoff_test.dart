import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/accounts/letter.dart';
import 'package:zerotrust_privacy/l10n/generated/app_l10n_en.dart';
import 'package:zerotrust_privacy/tasks/tasks_handoff.dart';
import 'package:zerotrust_privacy/ui/accounts_page.dart';
import 'package:zerotrust_privacy/ui/privacy_home.dart';

import 'support/app.dart';

void main() {
  final l = AppL10nEn();

  group('the day a task is due', () {
    test('a month after is the same day, or the shorter month\'s last', () {
      expect(oneMonthAfter(DateTime(2026, 12, 15)), DateTime(2027, 1, 15));
      expect(oneMonthAfter(DateTime(2027, 1, 31)), DateTime(2027, 2, 28));
      expect(oneMonthAfter(DateTime(2028, 1, 31)), DateTime(2028, 2, 29));
      expect(oneMonthAfter(DateTime(2027, 3, 31)), DateTime(2027, 4, 30));
    });

    test('a GDPR letter: one month; another law or none: 30 days', () {
      final sent = DateTime(2027, 1, 31, 18, 45);
      const input = LetterInput(service: 'Example Shop');
      final gdpr = letterReminderDraft(l, input, sent);
      expect(gdpr.title, "Check Example Shop's answer");
      expect(gdpr.notes, contains('a copy of my data'));
      expect(gdpr.dueDay, '2027-02-28');
      final israel = letterReminderDraft(
        l,
        input.copyWith(law: LetterLaw.israel, kind: LetterKind.delete),
        sent,
      );
      expect(israel.notes, contains('delete my data'));
      expect(israel.dueDay, '2027-03-02');
      expect(
        letterReminderDraft(
          l,
          input.copyWith(law: LetterLaw.none),
          sent,
        ).dueDay,
        '2027-03-02',
      );
    });
  });

  group('Fix later', () {
    late World world;
    setUp(() => world = World()..probe.installed.add(ztTasks()));

    Future<void> openFinding(
      WidgetTester tester, {
      Size size = pixel,
      Locale locale = const Locale('en'),
    }) async {
      await show(
        tester,
        const PrivacyHome(),
        world,
        size: size,
        locale: locale,
      );
      await tester.tap(byKey('finding-wirelessDebugging'));
      await tester.pumpAndSettle();
    }

    testWidgets('hands the finding to ZT Tasks, due in a week', (tester) async {
      await openFinding(tester);
      final accept = tester.getRect(byKey('finding-accept'));
      final later = tester.getRect(byKey('finding-later'));
      final hint = tester.getRect(byKey('finding-later-hint'));
      expect(later.top, greaterThanOrEqualTo(accept.bottom));
      expect(hint.top, greaterThanOrEqualTo(later.bottom));
      expect(later.left, 16);
      expect(later.right, pixel.width - 16);
      expect(later.height, greaterThanOrEqualTo(48));

      await tester.tap(byKey('finding-later'));
      await tester.pumpAndSettle();
      final draft = world.tasks.added.single;
      expect(draft.title, 'Wireless debugging is on');
      expect(draft.notes, contains('a paired computer on the same'));
      expect(draft.notes, contains('From ZT Privacy'));
      // World's clock is 28 November 2026.
      expect(draft.dueDay, '2026-12-05');
      expect(find.text(l.tasksNotOpened), findsNothing);
    });

    testWidgets('says so when ZT Tasks did not open', (tester) async {
      world.tasks.opens = false;
      await openFinding(tester);
      await tester.tap(byKey('finding-later'));
      await tester.pump();
      expect(find.text(l.tasksNotOpened), findsOneWidget);
    });

    testWidgets('not shown without ZT Tasks', (tester) async {
      world = World();
      await openFinding(tester);
      expect(byKey('finding-later'), findsNothing);
      expect(byKey('finding-later-hint'), findsNothing);
    });

    testWidgets('not shown once accepted', (tester) async {
      await openFinding(tester);
      await tester.tap(byKey('finding-accept'));
      await tester.pumpAndSettle();
      expect(byKey('finding-accept'), findsOneWidget);
      expect(byKey('finding-later'), findsNothing);
    });

    testWidgets('Hebrew on a small phone with big text fits', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openFinding(
        tester,
        size: const Size(320, 480),
        locale: const Locale('he'),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('לתקן אחר כך ב-ZT Tasks'), findsOneWidget);
      expectButtonsFit(tester, 320, atLeast: 3);
    });
  });

  group('a letter reminder', () {
    final today = DateTime(2026, 12, 7);

    testWidgets('comes after the ways to send, and follows the law picked', (
      tester,
    ) async {
      final world = World()..probe.installed.add(ztTasks());
      await show(
        tester,
        LetterPage(
          service: 'Example Shop',
          email: 'privacy@shop.example',
          today: today,
        ),
        world,
      );
      final copy = tester.getRect(byKey('letter-copy'));
      final remind = tester.getRect(byKey('letter-remind'));
      final hint = tester.getRect(byKey('letter-remind-hint'));
      expect(remind.top, greaterThanOrEqualTo(copy.bottom));
      expect(hint.top, greaterThanOrEqualTo(remind.bottom));
      expect(remind.width, copy.width);
      expect(find.text(l.letterRemindHintGdpr), findsOneWidget);

      await tester.tap(byKey('letter-remind'));
      await tester.pumpAndSettle();
      expect(world.tasks.added.single.dueDay, '2027-01-07');
      expect(world.tasks.added.single.title, "Check Example Shop's answer");

      await tester.tap(byKey('letter-law-LetterLaw.israel'));
      await tester.pumpAndSettle();
      expect(find.text(l.letterRemindHintOther), findsOneWidget);
      await tester.tap(byKey('letter-remind'));
      await tester.pumpAndSettle();
      expect(world.tasks.added.last.dueDay, '2027-01-06');
    });

    testWidgets('not shown without ZT Tasks', (tester) async {
      await show(
        tester,
        LetterPage(service: 'Example Shop', today: today),
        World(),
      );
      expect(byKey('letter-remind'), findsNothing);
      expect(byKey('letter-remind-hint'), findsNothing);
    });
  });
}
