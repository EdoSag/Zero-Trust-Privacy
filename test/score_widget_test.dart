import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:zerotrust_privacy/l10n/generated/app_l10n.dart';
import 'package:zerotrust_privacy/phone/phone_snapshot.dart';
import 'package:zerotrust_privacy/rules/score.dart';
import 'package:zerotrust_privacy/ui/privacy_home.dart';
import 'package:zerotrust_privacy/ui/score_page.dart';
import 'package:zerotrust_privacy/widget/privacy_summary.dart';
import 'package:zerotrust_privacy/widget/score_widget.dart';

import 'support/app.dart';
import 'support/fake_phone.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  group('what the widget shows', () {
    test('the score, how many to look at and the day, never an app', () async {
      final probe = pixelLikePhone();
      final report = PrivacyReport(
        phone: await readPhone(probe),
        accepted: const {},
      );
      final view = ScoreWidgetView.of(
        lookupAppL10n(const Locale('en')),
        report,
        DateTime(2026, 12, 6, 9),
      );
      expect(view.score, report.score);
      expect(view.title, 'Privacy score');
      expect(view.open, '${report.open.length} things to look at');
      expect(view.checked, 'Checked Dec 6');
      final words = view.toMap().values.join(' ');
      for (final app in probe.installed) {
        expect(words, isNot(contains(app.package)));
        expect(words, isNot(contains(app.label)));
      }
    });

    test('in Hebrew, and nothing to fix', () async {
      final report = PrivacyReport(
        phone: await readPhone(
          FakeProbe()
            ..installed = []
            ..values = facts(goodFacts())
            ..lists = const {},
        ),
        accepted: const {},
      );
      final view = ScoreWidgetView.of(
        lookupAppL10n(const Locale('he')),
        report,
        DateTime(2026, 12, 6, 9),
      );
      expect(view.score, 100);
      expect(view.title, 'ציון פרטיות');
      expect(view.open, 'אין מה לתקן. הכול מסודר.');
      expect(view.checked, startsWith('נבדק ב-6'));
    });
  });

  group('the app', () {
    late World world;
    setUp(() => world = World());

    testWidgets('opening the app tells the widget once', (tester) async {
      await show(tester, const PrivacyHome(), world);
      await tester.pumpAndSettle();
      expect(world.widget.shown, hasLength(1));
      final view = world.widget.shown.single;
      expect(view.score, lessThan(100));
      expect(view.open, endsWith('things to look at'));
      // The same score again is not sent again.
      await tester.pumpAndSettle();
      expect(world.widget.shown, hasLength(1));
    });

    testWidgets('other ZT apps get the score and how many are open, once', (
      tester,
    ) async {
      await show(tester, const PrivacyHome(), world);
      await tester.pumpAndSettle();
      final told = world.summary.published.single;
      expect(told.score, world.widget.shown.single.score);
      expect(told.open, 6);
      await tester.pumpAndSettle();
      expect(world.summary.published, hasLength(1));
    });

    test(
      'a view no widget took, or sent before signing out, is sent again',
      () async {
        final host = FakeScoreWidgetHost()..placed = false;
        final sender = ScoreWidgetSender(host);
        const view = ScoreWidgetView(
          score: 80,
          title: 'Privacy score',
          open: '2 things to look at',
          checked: 'Checked 6 Dec',
        );
        await sender.show(view);
        // Placed afterwards: the same view goes out again, and then once only.
        host.placed = true;
        await sender.show(view);
        await sender.show(view);
        expect(host.shown, hasLength(2));
        // Signed out and in again with the same score: the widget gets it.
        await sender.clear();
        await sender.show(view);
        expect(host.cleared, 1);
        expect(host.shown, hasLength(3));
      },
    );

    test(
      'the summary goes out again on a new day, a new count, or after sign-out',
      () async {
        final report = PrivacyReport(
          phone: await readPhone(pixelLikePhone()),
          accepted: const {},
        );
        final host = FakePrivacySummaryHost();
        final sender = PrivacySummarySender(host);
        await sender.publish(report, DateTime(2026, 12, 7, 9));
        await sender.publish(report, DateTime(2026, 12, 7, 18));
        expect(host.published, hasLength(1));
        await sender.publish(report, DateTime(2026, 12, 8, 9));
        expect(host.published, hasLength(2));
        await sender.clear();
        await sender.publish(report, DateTime(2026, 12, 8, 10));
        expect(host.cleared, 1);
        expect(host.published, hasLength(3));
        expect(host.published.last.open, report.open.length);
        expect(host.published.last.checkedAt, DateTime(2026, 12, 8, 10));
      },
    );

    testWidgets('the score page says the widget exists, at its end', (
      tester,
    ) async {
      await show(tester, const ScorePage(), world);
      expect(byKey('score-widget-hint'), findsOneWidget);
      expect(
        tester.getRect(byKey('score-widget-hint')).top,
        greaterThan(tester.getRect(byKey('score-month')).top),
      );
    });
  });
}
