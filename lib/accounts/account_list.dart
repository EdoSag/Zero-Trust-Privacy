import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// How hard JustDeleteMe found it to close an account there.
enum CloseDifficulty { easy, medium, hard, limited, impossible, unknown }

/// One service: where its account can be closed, and how.
class AccountSite {
  const AccountSite({
    required this.name,
    required this.difficulty,
    this.page,
    this.notes,
    this.notesHe,
    this.email,
    this.domains = const [],
  });

  factory AccountSite.fromJson(Map<String, Object?> json) => AccountSite(
    name: json['n']! as String,
    page: switch (json['u']) {
      final String url => Uri.tryParse(url),
      _ => null,
    },
    difficulty: CloseDifficulty.values.firstWhere(
      (d) => d.name == json['d'],
      orElse: () => CloseDifficulty.unknown,
    ),
    notes: json['t'] as String?,
    notesHe: json['h'] as String?,
    email: json['e'] as String?,
    domains: [for (final d in (json['m'] as List?) ?? const []) d as String],
  );

  final String name;

  /// The page where the account is closed, or that says how.
  final Uri? page;
  final CloseDifficulty difficulty;
  final String? notes;
  final String? notesHe;

  /// Where to write when it has to be asked for by email.
  final String? email;
  final List<String> domains;

  /// [domain] is one of this service's, or a part of one.
  bool hasDomain(String domain) {
    final d = domain.toLowerCase().trim();
    if (d.isEmpty) return false;
    return domains.any((own) => own == d || d.endsWith('.$own'));
  }
}

/// JustDeleteMe's list, inside the app. Nothing is looked up.
class AccountList {
  const AccountList(this.sites);

  factory AccountList.parse(String json) {
    final map = jsonDecode(json) as Map<String, Object?>;
    return AccountList([
      for (final site in (map['sites'] as List?) ?? const [])
        AccountSite.fromJson((site as Map).cast<String, Object?>()),
    ]);
  }

  static Future<AccountList> load(AssetBundle bundle) async =>
      AccountList.parse(
        await bundle.loadString('assets/accounts/accounts.json'),
      );

  final List<AccountSite> sites;

  /// The service with [domain] (a Breach watch service's), or null.
  AccountSite? forDomain(String domain) {
    for (final site in sites) {
      if (site.hasDomain(domain)) return site;
    }
    return null;
  }

  /// Services whose name or domain has [query] in it; names that start
  /// with it first.
  List<AccountSite> search(String query, {int limit = 50}) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    final starts = <AccountSite>[];
    final has = <AccountSite>[];
    for (final site in sites) {
      final name = site.name.toLowerCase();
      if (name.startsWith(q)) {
        starts.add(site);
      } else if (name.contains(q) || site.domains.any((d) => d.contains(q))) {
        has.add(site);
      }
    }
    return [...starts, ...has].take(limit).toList();
  }
}

final accountListProvider = FutureProvider<AccountList>(
  (ref) => AccountList.load(rootBundle),
);
