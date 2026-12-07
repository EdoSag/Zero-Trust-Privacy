import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_privacy/account/app_protection.dart';
import 'package:zerotrust_privacy/l10n/generated/app_l10n.dart';
import 'package:zerotrust_privacy/ui/account_page.dart';

import 'support/app.dart';
import 'support/fake_account.dart';
import 'support/fake_phone.dart';

AccountPage page() => AccountPage(now: () => accountNow);

void main() {
  final en = lookupAppL10n(const Locale('en'));

  group('an answer', () {
    test('is read without trusting its shape', () {
      final ok = AppProtection.fromAnswer({
        'state': 'ok',
        'values': {
          'auto_lock': '300',
          'biometric': 'true',
          'screenshots_allowed': 'false',
          'published_at': '2026-12-07T09:00:00.000Z',
          'hook': '1',
          'odd': 3,
          4: 'x',
        },
      });
      expect(ok.state, ProtectionState.ok);
      expect(ok.autoLock, const Duration(minutes: 5));
      expect(ok.biometric, isTrue);
      expect(ok.published, isTrue);
      expect(ok.weak, isFalse);
      expect(
        protectionText(en, ok),
        'Locks after 5 min · Fingerprint unlock on',
      );
      expect(
        AppProtection.fromAnswer({'state': 'no_hook'}).state,
        ProtectionState.noHook,
      );
      expect(
        AppProtection.fromAnswer({'state': 'other_signer'}).state,
        ProtectionState.otherSigner,
      );
      expect(AppProtection.fromAnswer(null).state, ProtectionState.noAnswer);
    });

    test(
      'staying unlocked, never locking, a late lock or screenshots are weak',
      () {
        AppProtection with_(Map<String, String> values) =>
            AppProtection.fromAnswer({
              'state': 'ok',
              'values': {
                'auto_lock': '60',
                'published_at': '2026-12-07T09:00:00Z',
                ...values,
              },
            });
        expect(with_(const {}).weak, isFalse);
        expect(with_(const {'stay_unlocked': 'true'}).weak, isTrue);
        expect(with_(const {'auto_lock': 'never'}).weak, isTrue);
        expect(with_(const {'auto_lock': '3600'}).weak, isTrue);
        expect(with_(const {'screenshots_allowed': 'true'}).weak, isTrue);
        // Not opened since it got the hook: nothing to judge yet.
        final unopened = AppProtection.fromAnswer({
          'state': 'ok',
          'values': {'auto_lock': 'never'},
        });
        expect(unopened.weak, isFalse);
        expect(
          protectionText(en, unopened),
          'Open it once to see how it locks',
        );
        expect(
          protectionText(
            en,
            with_(const {'stay_unlocked': 'true', 'local': 'true'}),
          ),
          'Stays unlocked even after closing · Used without an account',
        );
        expect(
          protectionText(en, with_(const {'auto_lock': '0'})),
          'Locks as soon as it leaves the screen',
        );
      },
    );
  });

  group('the account page', () {
    late World world;
    setUp(() {
      world = World();
      world.probe.installed = [
        ...somePhone(),
        userApp(ZtSuite.notes.androidPackage, 'ZT Notes'),
        userApp(ZtSuite.tasks.androidPackage, 'ZT Tasks'),
        userApp(ZtSuite.calendar.androidPackage, 'ZT Calendar'),
        userApp('dev.sagron.zerotrustprivacy', 'ZT Privacy'),
      ];
      world.suite.answers[ZtSuite.notes.androidPackage] =
          AppProtection.fromAnswer({
            'state': 'ok',
            'values': {
              'auto_lock': 'never',
              'screenshots_allowed': 'true',
              'published_at': '2026-12-07T09:00:00Z',
            },
          });
      world.suite.answers[ZtSuite.calendar.androidPackage] =
          const AppProtection(ProtectionState.otherSigner);
    });

    testWidgets('lists the other ZT apps after sharing, before the password', (
      tester,
    ) async {
      await show(tester, page(), world, height: 4000);
      final order = [
        'account-trip-links',
        'account-apps-intro',
        'account-app-notes',
        'account-app-tasks',
        'account-app-calendar',
        'account-apps-hint',
        'account-password-check',
      ];
      var bottom = 0.0;
      for (final key in order) {
        final rect = tester.getRect(byKey(key));
        expect(rect.top, greaterThanOrEqualTo(bottom), reason: key);
        bottom = rect.top;
      }
      // Not this app itself, and only apps that are installed.
      expect(byKey('account-app-privacy'), findsNothing);
      expect(byKey('account-app-fitness'), findsNothing);
      expect(
        find.text('Never locks on its own · Screenshots allowed'),
        findsOneWidget,
      );
      expect(byKey('account-app-weak-notes'), findsOneWidget);
      expect(byKey('account-app-weak-tasks'), findsNothing);
      expect(find.text('Update it to see how it locks'), findsOneWidget);
      expect(
        find.text('A test build signed with another key, so it does not tell'),
        findsOneWidget,
      );
    });

    testWidgets('with no other ZT app it says so, and no hint', (tester) async {
      world.probe.installed = somePhone();
      await show(tester, page(), world, height: 4000);
      expect(byKey('account-apps-none'), findsOneWidget);
      expect(byKey('account-apps-hint'), findsNothing);
    });

    testWidgets('in Hebrew on a small phone', (tester) async {
      await show(
        tester,
        page(),
        world,
        size: const Size(320, 640),
        locale: const Locale('he'),
        height: 6000,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('לא ננעלת מעצמה · צילומי מסך מותרים'), findsOneWidget);
    });
  });
}
