// Builds assets/accounts/accounts.json, the list of where and how to close
// an account, from JustDeleteMe's site list.
//
//   dart run tool/build_account_list.dart <sites.json> [fetched-on]
//
// The input is `_data/sites.json` of https://github.com/jdm-contrib/jdm
// (MIT licence, see assets/accounts/NOTICE.md). The app never fetches it:
// the list is built in, and matching happens on the phone.
//
// Kept: name, deletion page, how hard it is, the English notes (and the
// Hebrew ones where there are any), the email address to write to, and the
// domains. Left out: notes and pages in other languages.

import 'dart:convert';
import 'dart:io';

void main(List<String> arguments) {
  if (arguments.isEmpty) {
    stderr.writeln(
      'usage: dart run tool/build_account_list.dart <sites.json> [fetched-on]',
    );
    exit(64);
  }
  final sites = (jsonDecode(File(arguments[0]).readAsStringSync()) as List)
      .cast<Map<String, Object?>>();
  final out = <Map<String, Object?>>[];
  for (final site in sites) {
    final name = (site['name'] as String?)?.trim();
    final url = site['url'] as String?;
    if (name == null || name.isEmpty || url == null) continue;
    final uri = Uri.tryParse(url);
    final email = site['email'] as String?;
    out.add({
      'n': name,
      // Only web pages are opened; anything else is left out.
      if (uri != null && (uri.scheme == 'https' || uri.scheme == 'http'))
        'u': url,
      'd': site['difficulty'] ?? 'unknown',
      if (site['notes'] case final String notes when notes.trim().isNotEmpty)
        't': notes.trim(),
      if (site['notes_he'] case final String he when he.trim().isNotEmpty)
        'h': he.trim(),
      if (email != null && email.contains('@')) 'e': email.trim(),
      'm': [
        for (final domain in (site['domains'] as List?) ?? const [])
          (domain as String).toLowerCase(),
      ],
    });
  }
  out.sort(
    (a, b) => (a['n']! as String).toLowerCase().compareTo(
      (b['n']! as String).toLowerCase(),
    ),
  );
  final file = File('assets/accounts/accounts.json');
  file.writeAsStringSync(
    jsonEncode({
      'source': 'https://github.com/jdm-contrib/jdm',
      if (arguments.length > 1) 'fetched': arguments[1],
      'sites': out,
    }),
  );
  stdout.writeln('${out.length} sites written to ${file.path}');
}
