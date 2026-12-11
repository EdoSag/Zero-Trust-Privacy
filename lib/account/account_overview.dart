import 'package:zero_trust_core/zero_trust_core.dart';

/// One place the ZT account is signed in. Every ZT app signs in on its
/// own, so a phone with five ZT apps has five of these.
class SignIn {
  const SignIn({
    required this.id,
    required this.since,
    required this.lastUsed,
    this.userAgent,
    this.address,
    this.current = false,
  });

  factory SignIn.fromJson(Map<String, Object?> json) => SignIn(
    id: json['id']! as String,
    since: _time(json['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    lastUsed:
        _time(json['last_active']) ??
        _time(json['created_at']) ??
        DateTime.fromMillisecondsSinceEpoch(0),
    userAgent: json['user_agent'] as String?,
    address: json['ip'] as String?,
    current: json['current'] == true,
  );

  final String id;
  final DateTime since;
  final DateTime lastUsed;
  final String? userAgent;
  final String? address;

  /// The sign-in of this app on this phone: the one asking.
  final bool current;

  /// The app, from what it sends ("ZT Notes/0.10.0 (android)"). Null for
  /// app versions from before the apps said who they are.
  SignInApp? get app => SignInApp.parse(userAgent);
}

/// What a ZT app says about itself when it signs in.
class SignInApp {
  const SignInApp({required this.name, this.version, this.platform});

  final String name;
  final String? version;
  final String? platform;

  static final _pattern = RegExp(
    r'^(ZT [A-Za-z ]{1,24}?)(?:/([0-9A-Za-z.+_-]{1,40}))?(?: \(([a-z]{1,12})\))?$',
  );

  static SignInApp? parse(String? userAgent) {
    if (userAgent == null) return null;
    final match = _pattern.firstMatch(userAgent.trim());
    if (match == null) return null;
    return SignInApp(
      name: match.group(1)!,
      version: match.group(2),
      platform: match.group(3),
    );
  }
}

/// What one app keeps on the server for the account. All of it is sealed:
/// the server knows how much, not what.
class AppData {
  const AppData({
    required this.app,
    this.items = 0,
    this.itemBytes = 0,
    this.deleted = 0,
    this.files = 0,
    this.fileBytes = 0,
    this.lastChange,
  });

  factory AppData.fromJson(Map<String, Object?> json) => AppData(
    app: json['app']! as String,
    items: _int(json['items']),
    itemBytes: _int(json['item_bytes']),
    deleted: _int(json['deleted']),
    files: _int(json['files']),
    fileBytes: _int(json['file_bytes']),
    lastChange: _time(json['last_change']),
  );

  /// The app's data id (`notes`, `camera`).
  final String app;
  final int items;
  final int itemBytes;

  /// Markers for deleted items, kept so other phones delete them too.
  final int deleted;
  final int files;
  final int fileBytes;
  final DateTime? lastChange;

  int get bytes => itemBytes + fileBytes;
}

/// A shared space the account is in: a family circle, a shared list.
class SharedSpace {
  const SharedSpace({
    required this.app,
    required this.admin,
    required this.members,
    this.bytes = 0,
    this.since,
  });

  factory SharedSpace.fromJson(Map<String, Object?> json) => SharedSpace(
    app: json['app']! as String,
    admin: json['role'] == 'admin',
    members: _int(json['members']),
    bytes: _int(json['item_bytes']),
    since: _time(json['created_at']),
  );

  final String app;
  final bool admin;

  /// Everyone in it, the account included.
  final int members;
  final int bytes;
  final DateTime? since;
}

/// An invite the account made that can still be used, or was answered and
/// waits to be confirmed in its app.
class OpenInvite {
  const OpenInvite({
    required this.app,
    required this.answered,
    required this.made,
    required this.expires,
  });

  factory OpenInvite.fromJson(Map<String, Object?> json) => OpenInvite(
    app: json['app']! as String,
    answered: json['status'] == 'answered',
    made: _time(json['created_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    expires:
        _time(json['expires_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
  );

  final String app;
  final bool answered;
  final DateTime made;
  final DateTime expires;
}

/// A count of links of one kind, and when the last of them ends.
class LiveLinks {
  const LiveLinks({this.count = 0, this.lastEnds});

  factory LiveLinks.fromJson(Object? json) {
    if (json is! Map) return const LiveLinks();
    return LiveLinks(
      count: _int(json['count']),
      lastEnds: _time(json['last_expiry']),
    );
  }

  final int count;
  final DateTime? lastEnds;
}

/// What the server holds for and about the account, as counts, sizes and
/// dates (`zt_my_account_overview`).
class AccountOverview {
  const AccountOverview({
    this.apps = const [],
    this.spaces = const [],
    this.invites = const [],
    this.locationCircles = 0,
    this.locationLastSent,
    this.tripLinks = const LiveLinks(),
    this.bookingPages = 0,
    this.polls = const LiveLinks(),
  });

  factory AccountOverview.fromJson(Map<String, Object?> json) {
    List<T> list<T>(String key, T Function(Map<String, Object?>) read) => [
      if (json[key] case final List items)
        for (final item in items)
          if (item is Map) read(item.cast<String, Object?>()),
    ];
    final location = json['location'];
    final booking = json['booking_pages'];
    return AccountOverview(
      apps: list('apps', AppData.fromJson),
      spaces: list('spaces', SharedSpace.fromJson),
      invites: list('invites', OpenInvite.fromJson),
      locationCircles: location is Map ? _int(location['circles']) : 0,
      locationLastSent: location is Map ? _time(location['last_sent']) : null,
      tripLinks: LiveLinks.fromJson(json['trip_links']),
      bookingPages: booking is Map ? _int(booking['count']) : 0,
      polls: LiveLinks.fromJson(json['polls']),
    );
  }

  final List<AppData> apps;
  final List<SharedSpace> spaces;
  final List<OpenInvite> invites;

  /// Family circles that hold the account's last place.
  final int locationCircles;
  final DateTime? locationLastSent;
  final LiveLinks tripLinks;
  final int bookingPages;
  final LiveLinks polls;

  int get bytes => apps.fold(0, (sum, app) => sum + app.bytes);

  /// Links anyone who has them can open, without a ZT account.
  int get publicLinks => tripLinks.count + bookingPages + polls.count;
}

/// Something on the account page worth a look.
enum AccountFindingKind {
  /// The account is set to be deleted.
  deletionPending,

  /// Sign-ins not used for [oldSignIn].
  oldSignIns,

  /// Someone answered an invite and waits to be let in.
  answeredInvites,

  /// Invite links that still work.
  openInvites,

  /// The recovery key was never marked as kept.
  recoveryKey,
}

class AccountFinding {
  const AccountFinding(this.kind, {this.count = 1});

  final AccountFindingKind kind;
  final int count;
}

/// A sign-in unused this long is most likely an old phone or an app that
/// was removed.
const oldSignIn = Duration(days: 90);

/// The page's findings, most pressing first.
List<AccountFinding> accountFindings({
  required List<SignIn> signIns,
  required AccountOverview overview,
  required DateTime now,
  required bool recoveryKeyKept,
  DateTime? deletion,
}) {
  final old = signIns
      .where((s) => !s.current && now.difference(s.lastUsed) >= oldSignIn)
      .length;
  final answered = overview.invites.where((i) => i.answered).length;
  final open = overview.invites.length - answered;
  return [
    if (deletion != null)
      const AccountFinding(AccountFindingKind.deletionPending),
    if (old > 0) AccountFinding(AccountFindingKind.oldSignIns, count: old),
    if (answered > 0)
      AccountFinding(AccountFindingKind.answeredInvites, count: answered),
    if (!recoveryKeyKept) const AccountFinding(AccountFindingKind.recoveryKey),
    if (open > 0) AccountFinding(AccountFindingKind.openInvites, count: open),
  ];
}

/// "ZT Notes" for an app's data id; the id itself for one this version
/// doesn't know.
String appTitle(String appId) {
  final app = ZtSuite.byId(appId);
  return app == null ? appId : 'ZT ${app.name}';
}

int _int(Object? value) => value is num ? value.toInt() : 0;

DateTime? _time(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;
