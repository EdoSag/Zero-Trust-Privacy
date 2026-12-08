import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/account/account_overview.dart';
import 'package:zerotrust_privacy/choices/choices.dart';
import 'package:zerotrust_privacy/ui/account_page.dart';
import 'package:zerotrust_privacy/ui/password_check_page.dart';
import 'package:zerotrust_privacy/ui/privacy_home.dart';

import 'support/app.dart';
import 'support/fake_account.dart';

double top(WidgetTester tester, String key) => tester.getRect(byKey(key)).top;

AccountPage page() => AccountPage(now: () => accountNow);

void main() {
  late World world;
  setUp(() => world = World());

  testWidgets('the door sits after Breach watch and opens the page', (
    tester,
  ) async {
    await show(tester, const PrivacyHome(), world);
    expect(
      top(tester, 'home-account'),
      greaterThan(top(tester, 'home-breaches')),
    );
    expect(top(tester, 'home-account'), lessThan(top(tester, 'home-apk')));
    await tester.tap(byKey('home-account'));
    await tester.pumpAndSettle();
    expect(find.byType(AccountPage), findsOneWidget);
    expect(byKey('account-email'), findsOneWidget);
  });

  testWidgets('without an account there is no account door', (tester) async {
    world
      ..local = true
      ..userId = 'local';
    await show(tester, const PrivacyHome(), world);
    expect(byKey('home-breaches'), findsOneWidget);
    expect(byKey('home-account'), findsNothing);
  });

  testWidgets('findings come first, then sign-ins, data and sharing', (
    tester,
  ) async {
    await show(tester, page(), world, height: 4000);
    final order = [
      'account-email',
      'account-finding-oldSignIns',
      'account-finding-answeredInvites',
      'account-finding-recoveryKey',
      'account-finding-openInvites',
      'account-sign-in-this',
      'account-sign-in-notes',
      'account-sign-in-unknown',
      'account-sign-in-old-phone',
      'account-end-others',
      'account-data-intro',
      'account-data-notes',
      'account-data-gallery',
      'account-space-0',
      'account-space-1',
      'account-invite-0',
      'account-invite-1',
      'account-location',
      'account-trip-links',
      'account-apps-none',
      'account-password-check',
      'account-settings',
      'account-privacy',
    ];
    var bottom = 0.0;
    for (final key in order) {
      final rect = tester.getRect(byKey(key));
      expect(rect.top, greaterThanOrEqualTo(bottom), reason: key);
      bottom = rect.top;
    }
    expect(find.text('This app on this phone'), findsOneWidget);
    expect(find.text('ZT Notes'), findsWidgets);
    expect(find.text('A ZT app (an older version)'), findsNWidgets(2));
    expect(
      find.text("One sign-in hasn't been used for 90 days"),
      findsOneWidget,
    );
    // This app's own sign-in can only be ended by signing out.
    expect(byKey('account-end-this'), findsNothing);
    expect(byKey('account-end-notes'), findsOneWidget);
    expectButtonsFit(tester, pixel.width, atLeast: 3);
  });

  testWidgets('ends one sign-in after asking', (tester) async {
    await show(tester, page(), world);
    await tester.tap(byKey('account-end-notes'));
    await tester.pumpAndSettle();
    expect(find.text('End this sign-in?'), findsOneWidget);
    await tester.tap(byKey('account-confirm-cancel'));
    await tester.pumpAndSettle();
    expect(world.account.ended, isEmpty);

    await tester.tap(byKey('account-end-notes'));
    await tester.pumpAndSettle();
    await tester.tap(byKey('account-confirm'));
    await tester.pumpAndSettle();
    expect(world.account.ended, ['notes']);
    expect(find.text('One sign-in ended.'), findsOneWidget);
    expect(byKey('account-sign-in-notes'), findsNothing);
  });

  testWidgets('ends the sign-ins not used for 90 days', (tester) async {
    await show(tester, page(), world);
    await tester.tap(byKey('account-end-old'));
    await tester.pumpAndSettle();
    await tester.tap(byKey('account-confirm'));
    await tester.pumpAndSettle();
    expect(world.account.ended, ['old-phone']);
    expect(byKey('account-finding-oldSignIns'), findsNothing);
  });

  testWidgets('signs out everywhere else', (tester) async {
    await show(tester, page(), world);
    await tester.tap(byKey('account-end-others'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out everywhere else?'), findsOneWidget);
    await tester.tap(byKey('account-confirm'));
    await tester.pumpAndSettle();
    expect(world.account.endedOthers, 1);
    expect(find.text('Signed out everywhere else.'), findsOneWidget);
    expect(byKey('account-end-others'), findsNothing);
  });

  testWidgets('ticking the recovery key keeps it ticked', (tester) async {
    await show(tester, page(), world);
    await tester.tap(byKey('account-recovery-kept'));
    await tester.pumpAndSettle();
    expect(world.choices.now.checked, contains(Choices.recoveryKeyKept));
    expect(byKey('account-finding-recoveryKey'), findsNothing);
  });

  testWidgets('a pending deletion comes first', (tester) async {
    world.account.deletionDate = DateTime(2026, 12, 20);
    await show(tester, page(), world);
    expect(
      top(tester, 'account-finding-deletionPending'),
      lessThan(top(tester, 'account-finding-oldSignIns')),
    );
    expect(find.textContaining('2026-12-20'), findsOneWidget);
  });

  testWidgets('a tidy account says so', (tester) async {
    world.account
      ..sessions = [someSignIns().first]
      ..data = const AccountOverview();
    await world.choices.save(
      world.choices.now.copyWith(checked: {Choices.recoveryKeyKept}),
    );
    await show(tester, page(), world);
    expect(byKey('account-all-good'), findsOneWidget);
    expect(byKey('account-data-none'), findsOneWidget);
    expect(byKey('account-share-none'), findsOneWidget);
    expect(byKey('account-end-others'), findsNothing);
  });

  testWidgets('no server: says why and tries again', (tester) async {
    world.account.failure = Exception('offline');
    await show(tester, page(), world);
    expect(byKey('account-failed'), findsOneWidget);
    world.account.failure = null;
    await tester.tap(byKey('account-retry'));
    await tester.pumpAndSettle();
    expect(byKey('account-sign-in-this'), findsOneWidget);
  });

  testWidgets('opens the password check', (tester) async {
    await show(tester, page(), world);
    await tester.tap(byKey('account-password-check'));
    await tester.pumpAndSettle();
    expect(find.byType(PasswordCheckPage), findsOneWidget);
  });

  testWidgets('fits a small phone in Hebrew', (tester) async {
    await show(tester, page(), world, size: smallPhone, locale: hebrew);
    expect(find.text('האפליקציה הזאת בטלפון הזה'), findsOneWidget);
    expectButtonsFit(tester, smallPhone.width, atLeast: 3);
    for (final key in ['account-sign-in-notes', 'account-data-notes']) {
      final rect = tester.getRect(byKey(key));
      expect(rect.right, lessThanOrEqualTo(smallPhone.width), reason: key);
    }
  });
}
