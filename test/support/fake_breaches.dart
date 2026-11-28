import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:zerotrust_privacy/breaches/breach_source.dart';
import 'package:zerotrust_privacy/breaches/watched_service.dart';

/// One entry of the list, with the keys and value shapes Have I Been Pwned
/// serves (read from the live service on 2026-11-28).
Map<String, Object?> breachJson(
  String name, {
  String? title,
  String domain = '',
  String date = '2020-01-15',
  String added = '2020-02-01T10:00:00Z',
  int accounts = 1000,
  List<String> leaked = const ['Email addresses', 'Passwords'],
  String description = 'In January 2020, the service was breached.',
  bool verified = true,
  bool fabricated = false,
  String? disclosure,
}) => {
  'Name': name,
  'Title': title ?? name,
  'Domain': domain,
  'BreachDate': date,
  'AddedDate': added,
  'ModifiedDate': added,
  'PwnCount': accounts,
  'Description': description,
  'LogoPath': 'https://logos.haveibeenpwned.com/$name.png',
  'Attribution': null,
  'DisclosureUrl': disclosure,
  'DataClasses': leaked,
  'IsVerified': verified,
  'IsFabricated': fabricated,
  'IsSensitive': false,
  'IsRetired': false,
  'IsSpamList': false,
  'IsMalware': false,
  'IsSubscriptionFree': false,
  'IsStealerLog': false,
};

final adobe = breachJson(
  'Adobe',
  domain: 'adobe.com',
  date: '2013-10-04',
  added: '2013-12-04T00:00:00Z',
  accounts: 152445165,
  leaked: const ['Email addresses', 'Password hints', 'Passwords', 'Usernames'],
  description:
      'In October 2013, 153 million Adobe accounts were breached. '
      'The <a href="https://example.org/a" target="_blank" rel="noopener">'
      'password hints</a> were &quot;in plain text&quot; &amp; easy to read.',
);

final linkedIn = breachJson(
  'LinkedIn',
  domain: 'linkedin.com',
  date: '2012-05-05',
  added: '2016-05-21T21:35:40Z',
  accounts: 164611595,
);

final linkedInScraped = breachJson(
  'LinkedInScrape',
  title: 'LinkedIn Scraped Data (2021)',
  domain: 'linkedin.com',
  date: '2021-04-08',
  added: '2021-10-02T21:39:21Z',
  accounts: 125698496,
  leaked: const ['Email addresses', 'Job titles', 'Names', 'Phone numbers'],
);

final shop = breachJson(
  'CornerShop',
  title: 'Corner Shop',
  domain: 'cornershop.example',
  date: '2025-03-02',
  added: '2025-04-01T08:00:00Z',
  accounts: 48211,
  leaked: const ['Credit cards', 'Email addresses', 'Physical addresses'],
  verified: false,
  disclosure: 'https://cornershop.example/notice',
);

final bromcom = breachJson(
  'Bromcom',
  domain: 'bromcom.com',
  date: '2026-09-06',
  added: '2026-11-23T06:36:04Z',
  accounts: 355051,
  leaked: const ['Email addresses'],
);

/// Data that belongs to no single service.
final collection = breachJson(
  'Collection1',
  title: 'Collection #1',
  date: '2019-01-07',
  added: '2019-01-16T21:46:07Z',
  accounts: 772904991,
);

/// Six breaches of five services, one of them newer than the rest.
List<Map<String, Object?>> someBreaches() => [
  adobe,
  linkedIn,
  linkedInScraped,
  shop,
  bromcom,
  collection,
];

/// Stands in for Have I Been Pwned, and counts what it is asked.
class FakeBreachSource implements BreachSource {
  FakeBreachSource([List<Map<String, Object?>>? list])
    : list = list ?? someBreaches();

  /// What the list holds right now.
  List<Map<String, Object?>> list;

  /// Thrown by every question while set.
  Object? failure;

  /// When set, a question waits for it: lets a test look at the screen
  /// while the answer is on its way.
  Completer<void>? hold;

  /// How often each password was seen.
  final passwords = <String, int>{};

  int allAsked = 0;
  int latestAsked = 0;

  /// Every five characters the password check was asked about.
  final ranges = <String>[];

  Future<void> _wait() async {
    await hold?.future;
    if (failure != null) throw failure!;
  }

  @override
  Future<String> allBreaches() async {
    allAsked++;
    await _wait();
    return jsonEncode(list);
  }

  @override
  Future<String> latestBreach() async {
    latestAsked++;
    await _wait();
    final newest = [...list]
      ..sort(
        (a, b) =>
            (b['AddedDate']! as String).compareTo(a['AddedDate']! as String),
      );
    return jsonEncode(newest.first);
  }

  @override
  Future<String> passwordRange(String prefix) async {
    ranges.add(prefix);
    await _wait();
    return [
      // What the real service adds around a match: other endings, and
      // made-up ones with a count of 0.
      '003CD215739D7C1B2218670D26F81408237:2',
      for (final entry in passwords.entries)
        if (hashOf(entry.key).startsWith(prefix))
          '${hashOf(entry.key).substring(5)}:${entry.value}',
      'FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFF:0',
    ].join('\r\n');
  }

  static String hashOf(String password) =>
      sha1.convert(utf8.encode(password)).toString().toUpperCase();
}

/// The watched services kept in memory.
class MemoryWatch implements WatchRepository {
  final now = <String, WatchedService>{};
  Object? failure;
  int saves = 0;

  /// A store that tells of a write before the write is done.
  bool slow = false;
  final _changes = StreamController<List<WatchedService>>.broadcast();

  /// Puts [services] there as if they had been saved earlier.
  void put(Iterable<WatchedService> services) {
    for (final service in services) {
      now[service.id] = service;
    }
    _changes.add(now.values.toList());
  }

  @override
  Stream<List<WatchedService>> watch() {
    // What is there now and every change after it, with no gap between
    // the two for a change to fall into.
    late final StreamController<List<WatchedService>> out;
    StreamSubscription<List<WatchedService>>? changes;
    out = StreamController(
      onListen: () {
        out.add(now.values.toList());
        changes = _changes.stream.listen(out.add);
      },
      onCancel: () => changes?.cancel(),
    );
    return out.stream;
  }

  @override
  Future<void> save(WatchedService service) async {
    if (failure != null) throw failure!;
    saves++;
    now[service.id] = service;
    _changes.add(now.values.toList());
    if (slow) {
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    }
  }

  @override
  Future<void> remove(String id) async {
    if (failure != null) throw failure!;
    now.remove(id);
    _changes.add(now.values.toList());
  }
}
