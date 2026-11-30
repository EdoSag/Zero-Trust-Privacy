import 'dart:convert';

/// One known breach of a service, as Have I Been Pwned describes it.
class Breach {
  const Breach({
    required this.name,
    required this.title,
    required this.domain,
    required this.breachDate,
    required this.addedAt,
    required this.accounts,
    required this.description,
    required this.dataClasses,
    this.verified = true,
    this.fabricated = false,
    this.disclosureUrl,
  });

  /// Reads one entry of the list. Null when it has no name: every other
  /// part may be missing and the breach is still worth showing.
  static Breach? fromJson(Object? json) {
    if (json is! Map) return null;
    final name = json['Name'];
    if (name is! String || name.isEmpty) return null;
    final title = json['Title'];
    final domain = json['Domain'];
    final date = json['BreachDate'];
    final added = json['AddedDate'];
    final count = json['PwnCount'];
    final text = json['Description'];
    final classes = json['DataClasses'];
    final link = json['DisclosureUrl'];
    return Breach(
      name: name,
      title: title is String && title.isNotEmpty ? title : name,
      domain: domain is String ? normalDomain(domain) ?? '' : '',
      breachDate: date is String ? DateTime.tryParse(date) : null,
      addedAt: added is String ? DateTime.tryParse(added)?.toUtc() : null,
      accounts: count is int ? count : 0,
      description: text is String ? plainText(text) : '',
      dataClasses: [
        if (classes is List)
          for (final item in classes)
            if (item is String) item,
      ],
      verified: json['IsVerified'] != false,
      fabricated: json['IsFabricated'] == true,
      disclosureUrl: link is String ? _webLink(link) : null,
    );
  }

  /// Never changes, and names the breach in what the app keeps.
  final String name;

  /// What to call it on screen.
  final String title;

  /// The site that was breached, lower case with no `www.`. Empty for
  /// collections of data that belong to no single service.
  final String domain;

  /// The day it happened, as far as anyone knows.
  final DateTime? breachDate;

  /// When Have I Been Pwned added it to the list.
  final DateTime? addedAt;

  /// How many accounts were in it.
  final int accounts;

  /// A few sentences in English, with the links taken out.
  final String description;

  /// What leaked, in Have I Been Pwned's own words ("Email addresses").
  final List<String> dataClasses;

  /// False when nobody could confirm that the breach is real.
  final bool verified;

  /// True when part of the data was made up.
  final bool fabricated;

  /// The service's own page about the breach, when there is one.
  final Uri? disclosureUrl;

  static Uri? _webLink(String text) {
    final link = Uri.tryParse(text);
    return link != null && link.isScheme('https') && link.host.isNotEmpty
        ? link
        : null;
  }
}

/// Every breach in [body], the text of Have I Been Pwned's list. Entries
/// that cannot be read are left out; a text that is not a list at all is a
/// [FormatException].
List<Breach> parseBreaches(String body) {
  final json = jsonDecode(body);
  if (json is! List) throw const FormatException('not a list of breaches');
  return [
    for (final entry in json)
      if (Breach.fromJson(entry) case final breach?) breach,
  ];
}

/// One entry, as the "latest breach" address gives it. Null when it cannot
/// be read.
Breach? parseBreach(String body) {
  try {
    return Breach.fromJson(jsonDecode(body));
  } on FormatException {
    return null;
  }
}

/// A site's name the way the list writes it: `Example.com/login` and
/// `https://www.example.com` both become `example.com`. Null for anything
/// that is not a site's name.
String? normalDomain(String typed) {
  var text = typed.trim().toLowerCase();
  final scheme = text.indexOf('://');
  if (scheme >= 0) text = text.substring(scheme + 3);
  final end = text.indexOf(RegExp('[/?#:]'));
  if (end >= 0) text = text.substring(0, end);
  if (text.startsWith('www.')) text = text.substring(4);
  while (text.endsWith('.')) {
    text = text.substring(0, text.length - 1);
  }
  return _domain.hasMatch(text) && text.length <= 253 ? text : null;
}

/// Names joined by dots, the last of them at least two characters that
/// start with a letter: `1.2.3.4` and `a.b` are not sites.
final _domain = RegExp(
  r'^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z][a-z0-9-]*[a-z0-9]$',
);

/// Whether a breach of [breached] is a breach of the service at [watched]:
/// the same site, or one of them is a part of the other
/// (`forums.example.com` and `example.com`).
bool sameService(String watched, String breached) {
  if (watched.isEmpty || breached.isEmpty) return false;
  return watched == breached ||
      breached.endsWith('.$watched') ||
      watched.endsWith('.$breached');
}

/// The words of a piece of HTML: tags dropped, `&amp;` and its kind turned
/// back into the characters they stand for.
String plainText(String html) {
  final text = html.replaceAll(RegExp('<[^>]*>'), '');
  return text
      .replaceAllMapped(RegExp('&(#x[0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);'), (
        match,
      ) {
        final code = match[1]!;
        if (code.startsWith('#')) {
          final hex = code.startsWith('#x') || code.startsWith('#X');
          final value = int.tryParse(
            code.substring(hex ? 2 : 1),
            radix: hex ? 16 : 10,
          );
          return value != null && value > 0 && value <= 0x10FFFF
              ? String.fromCharCode(value)
              : match[0]!;
        }
        return _entities[code] ?? match[0]!;
      })
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

const _entities = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'nbsp': ' ',
  'ndash': '–',
  'mdash': '—',
  'rsquo': '’',
  'lsquo': '‘',
  'rdquo': '”',
  'ldquo': '“',
  'hellip': '…',
};

/// A service that shows up in the list: one site, and every breach of it.
class BreachedService {
  const BreachedService({
    required this.domain,
    required this.name,
    required this.breaches,
  });

  final String domain;

  /// The shortest title among its breaches: "LinkedIn", not "LinkedIn
  /// Scraped Data (2021)".
  final String name;

  /// Newest first.
  final List<Breach> breaches;
}

/// The whole list, ready to be asked about one service.
class BreachList {
  BreachList(Iterable<Breach> breaches)
    : breaches = [...breaches]..sort(_newestFirst);

  /// Newest first, by the day each was added to the list.
  final List<Breach> breaches;

  /// The services that can be picked: every site with a name, by name.
  late final List<BreachedService> services = _services();

  /// What tells one version of the list from the next: the breach added
  /// last. Null for an empty list.
  String? get marker => breaches.isEmpty ? null : markerOf(breaches.first);

  static String markerOf(Breach breach) =>
      '${breach.name}|${breach.addedAt?.toIso8601String() ?? ''}';

  /// Every breach of the service at [domain], newest first.
  List<Breach> of(String domain) => [
    for (final breach in breaches)
      if (sameService(domain, breach.domain)) breach,
  ];

  List<BreachedService> _services() {
    final byDomain = <String, List<Breach>>{};
    for (final breach in breaches) {
      if (breach.domain.isEmpty) continue;
      byDomain.putIfAbsent(breach.domain, () => []).add(breach);
    }
    return [
      for (final entry in byDomain.entries)
        BreachedService(
          domain: entry.key,
          name: entry.value
              .map((b) => b.title)
              .reduce((a, b) => b.length < a.length ? b : a),
          breaches: entry.value,
        ),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  static int _newestFirst(Breach a, Breach b) {
    final added = (b.addedAt?.millisecondsSinceEpoch ?? 0).compareTo(
      a.addedAt?.millisecondsSinceEpoch ?? 0,
    );
    return added != 0 ? added : a.name.compareTo(b.name);
  }
}
