import 'package:zerotrust_privacy/account/account_overview.dart';
import 'package:zerotrust_privacy/account/account_source.dart';

/// The time the account tests go by.
final accountNow = DateTime(2026, 12, 6, 12);

DateTime daysBefore(int days) => accountNow.subtract(Duration(days: days));

/// Edo's account as the server would describe it: this app, Notes on the
/// same phone, an old phone not used for half a year, and a sign-in from
/// an app version that doesn't say what it is.
List<SignIn> someSignIns() => [
  SignIn(
    id: 'this',
    since: daysBefore(2),
    lastUsed: accountNow,
    userAgent: 'ZT Privacy/0.11.0 (android)',
    address: '203.0.113.7',
    current: true,
  ),
  SignIn(
    id: 'notes',
    since: daysBefore(20),
    lastUsed: daysBefore(1),
    userAgent: 'ZT Notes/0.10.0 (android)',
    address: '203.0.113.7',
  ),
  SignIn(
    id: 'unknown',
    since: daysBefore(30),
    lastUsed: daysBefore(10),
    userAgent: 'Dart/3.13 (dart:io)',
  ),
  SignIn(
    id: 'old-phone',
    since: daysBefore(300),
    lastUsed: daysBefore(180),
    userAgent: 'Dart/3.13 (dart:io)',
    address: '198.51.100.4',
  ),
];

AccountOverview someOverview() => AccountOverview(
  apps: [
    AppData(
      app: 'notes',
      items: 120,
      itemBytes: 1200000,
      lastChange: daysBefore(1),
    ),
    const AppData(
      app: 'gallery',
      items: 3,
      itemBytes: 3000,
      files: 3,
      fileBytes: 4000000,
    ),
  ],
  spaces: const [
    SharedSpace(app: 'family', admin: true, members: 4),
    SharedSpace(app: 'notes', admin: false, members: 2),
  ],
  invites: [
    OpenInvite(
      app: 'family',
      answered: false,
      made: daysBefore(1),
      expires: daysBefore(-6),
    ),
    OpenInvite(
      app: 'notes',
      answered: true,
      made: daysBefore(2),
      expires: daysBefore(-5),
    ),
  ],
  locationCircles: 1,
  locationLastSent: daysBefore(0),
  tripLinks: LiveLinks(count: 1, lastEnds: daysBefore(-1)),
);

class FakeAccountSource implements AccountSource {
  @override
  String? email = 'edo@example.com';

  List<SignIn> sessions = someSignIns();
  AccountOverview data = someOverview();
  DateTime? deletionDate;
  Object? failure;
  final ended = <String>[];
  int endedOthers = 0;

  @override
  Future<List<SignIn>> signIns() async {
    if (failure != null) throw failure!;
    return sessions;
  }

  @override
  Future<AccountOverview> overview() async {
    if (failure != null) throw failure!;
    return data;
  }

  @override
  Future<DateTime?> deletion() async => deletionDate;

  @override
  Future<bool> endSignIn(String id) async {
    final before = sessions.length;
    sessions = [
      for (final s in sessions)
        if (s.id != id || s.current) s,
    ];
    if (sessions.length == before) return false;
    ended.add(id);
    return true;
  }

  @override
  Future<void> endOtherSignIns() async {
    endedOthers++;
    sessions = [
      for (final s in sessions)
        if (s.current) s,
    ];
  }
}
