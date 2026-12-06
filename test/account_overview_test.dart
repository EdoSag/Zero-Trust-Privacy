import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/account/account_overview.dart';

import 'support/fake_account.dart';

void main() {
  test('reads the server overview as the database returns it', () {
    final overview = AccountOverview.fromJson({
      'apps': [
        {
          'app': 'notes',
          'items': 2,
          'item_bytes': 50,
          'deleted': 1,
          'files': 0,
          'file_bytes': 0,
          'last_change': '2026-12-06T10:00:00+00:00',
        },
        {
          'app': 'gallery',
          'items': 0,
          'item_bytes': 0,
          'deleted': 0,
          'files': 1,
          'file_bytes': 2000,
          'last_change': null,
        },
      ],
      'spaces': [
        {
          'app': 'family',
          'role': 'admin',
          'members': 2,
          'item_bytes': 0,
          'created_at': '2026-11-01T00:00:00+00:00',
        },
      ],
      'invites': [
        {
          'app': 'family',
          'status': 'open',
          'created_at': '2026-12-05T00:00:00+00:00',
          'expires_at': '2026-12-12T00:00:00+00:00',
        },
        {
          'app': 'family',
          'status': 'answered',
          'created_at': '2026-12-05T00:00:00+00:00',
          'expires_at': '2026-12-12T00:00:00+00:00',
        },
      ],
      'location': {'circles': 1, 'last_sent': '2026-12-06T09:00:00+00:00'},
      'trip_links': {'count': 1, 'last_expiry': '2026-12-06T14:00:00+00:00'},
      'booking_pages': {'count': 0},
      'polls': {'count': 0, 'last_expiry': null},
    });
    expect(overview.apps.map((a) => a.app), ['notes', 'gallery']);
    expect(overview.bytes, 2050);
    expect(overview.apps.first.lastChange, isNotNull);
    expect(overview.spaces.single.admin, isTrue);
    expect(overview.invites.where((i) => i.answered), hasLength(1));
    expect(overview.locationCircles, 1);
    expect(overview.publicLinks, 1);
  });

  test('an empty or partial answer is nothing, not a failure', () {
    final overview = AccountOverview.fromJson(const {});
    expect(overview.apps, isEmpty);
    expect(overview.publicLinks, 0);
    expect(overview.locationLastSent, isNull);
  });

  test('a sign-in names its app when the app says what it is', () {
    final row = SignIn.fromJson(const {
      'id': 'a',
      'created_at': '2026-12-01T00:00:00+00:00',
      'last_active': '2026-12-06T00:00:00+00:00',
      'user_agent': 'ZT Notes/0.10.0 (android)',
      'ip': '203.0.113.7',
      'current': false,
    });
    expect(row.app?.name, 'ZT Notes');
    expect(row.app?.version, '0.10.0');
    expect(row.app?.platform, 'android');
    expect(SignInApp.parse('Dart/3.13 (dart:io)'), isNull);
    expect(SignInApp.parse('ZT Privacy'), isA<SignInApp>());
    expect(SignInApp.parse('ZT Evil/1 (android) <script>'), isNull);
    expect(SignInApp.parse(null), isNull);
  });

  test('findings: deletion first, then old sign-ins, answers, the key', () {
    final findings = accountFindings(
      signIns: someSignIns(),
      overview: someOverview(),
      now: accountNow,
      recoveryKeyKept: false,
      deletion: daysBefore(-20),
    );
    expect(findings.map((f) => f.kind), [
      AccountFindingKind.deletionPending,
      AccountFindingKind.oldSignIns,
      AccountFindingKind.answeredInvites,
      AccountFindingKind.recoveryKey,
      AccountFindingKind.openInvites,
    ]);
    expect(findings[1].count, 1);
  });

  test('this sign-in is never old, and a tidy account has nothing', () {
    final findings = accountFindings(
      signIns: [
        SignIn(
          id: 'this',
          since: daysBefore(400),
          lastUsed: daysBefore(200),
          current: true,
        ),
      ],
      overview: const AccountOverview(),
      now: accountNow,
      recoveryKeyKept: true,
    );
    expect(findings, isEmpty);
  });

  test('app names come from the suite', () {
    expect(appTitle('notes'), 'ZT Notes');
    expect(appTitle('something_new'), 'something_new');
  });
}
