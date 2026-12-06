/// Strips the tracking parts from a web link: the bits a site or an app adds
/// so that it can tell who shared the link, where it was clicked, or which
/// ad led there. Runs on the phone only; the link is never opened or looked
/// up.
///
/// The lists below are written for this app. They take out only parts known
/// to track, so a cleaned link still opens the same page.
library;

/// What cleaning one link came to.
class CleanedLink {
  const CleanedLink({
    required this.original,
    required this.cleaned,
    required this.removed,
    this.unwrappedFrom,
  });

  /// The link as it was found in the shared text.
  final String original;

  /// The same link without its tracking parts.
  final String cleaned;

  /// The parts taken out, as `name=value` (or the path part for a site that
  /// tracks in the path), in the order they were found.
  final List<String> removed;

  /// The site that wrapped the link to count the click (`www.google.com`),
  /// when the real link was taken out of it.
  final String? unwrappedFrom;

  bool get changed => cleaned != original;
}

/// Finds the first web link in [text] (a shared text often has words around
/// it) and cleans it. Null when there is no link.
CleanedLink? cleanLinkIn(String text) {
  final match = _link.firstMatch(text);
  if (match == null) return null;
  var link = match.group(0)!;
  // A link at the end of a sentence: the full stop is not part of it.
  while (link.isNotEmpty && '.,;:!?)]}\'"»'.contains(link[link.length - 1])) {
    // A closing bracket that pairs with one inside the link is part of it
    // (Wikipedia's "Mercury_(planet)").
    if (link.endsWith(')') &&
        '('.allMatches(link).length >= ')'.allMatches(link).length) {
      break;
    }
    link = link.substring(0, link.length - 1);
  }
  return cleanLink(link);
}

final _link = RegExp(r'''https?://[^\s<>"']+''', caseSensitive: false);

/// Cleans one link. A text that is not a web link comes back unchanged.
CleanedLink cleanLink(String link) {
  final removed = <String>[];
  String? unwrappedFrom;
  var current = Uri.tryParse(link);
  if (current == null || !current.hasScheme || current.host.isEmpty) {
    return CleanedLink(original: link, cleaned: link, removed: const []);
  }
  // Links wrapped by a site that counts the click: the real link is a
  // parameter. A link can be wrapped more than once.
  for (var i = 0; i < 3; i++) {
    final inner = _unwrap(current!);
    if (inner == null) break;
    unwrappedFrom ??= current.host;
    current = inner;
  }
  final uri = current!;
  final host = uri.host.toLowerCase();

  var path = uri.path;
  // Amazon puts its tracking in the path: /dp/B000/ref=sr_1_1
  if (_isSite(host, 'amazon')) {
    final ref = RegExp(r'/ref=[^/]*$').firstMatch(path);
    if (ref != null) {
      removed.add(ref.group(0)!.substring(1));
      path = path.substring(0, ref.start);
    }
  }

  final query = uri.hasQuery ? uri.query : '';
  final kept = <String>[];
  if (query.isNotEmpty) {
    for (final part in query.split('&')) {
      if (part.isEmpty) continue;
      final name = _decode(part.split('=').first, query: true);
      if (_tracks(name.toLowerCase(), host)) {
        removed.add(_decode(part, query: true));
      } else {
        kept.add(part);
      }
    }
  }

  // Built by hand, not by Uri, so that every kept part stays exactly as it
  // was written (Uri would re-encode some of them).
  final buffer = StringBuffer()
    ..write(uri.scheme)
    ..write('://');
  if (uri.userInfo.isNotEmpty) buffer.write('${uri.userInfo}@');
  buffer.write(uri.host);
  if (uri.hasPort) buffer.write(':${uri.port}');
  buffer.write(path);
  if (kept.isNotEmpty) buffer.write('?${kept.join('&')}');
  final fragment = uri.hasFragment ? uri.fragment : '';
  if (fragment.isNotEmpty && !_tracksFragment(fragment)) {
    buffer.write('#$fragment');
  } else if (fragment.isNotEmpty) {
    removed.add('#$fragment');
  }
  final cleaned = buffer.toString();
  return CleanedLink(
    original: link,
    cleaned: removed.isEmpty && unwrappedFrom == null ? link : cleaned,
    removed: removed,
    unwrappedFrom: unwrappedFrom,
  );
}

/// Parameters that only track, on every site.
const _everywhere = {
  'fbclid',
  'gclid',
  'gclsrc',
  'dclid',
  'gbraid',
  'wbraid',
  'msclkid',
  'yclid',
  'ttclid',
  'twclid',
  'li_fat_id',
  'igshid',
  'igsh',
  'mc_cid',
  'mc_eid',
  'mkt_tok',
  '_hsenc',
  '_hsmi',
  '__hstc',
  '__hssc',
  '__hsfp',
  'hsctatracking',
  'oly_anon_id',
  'oly_enc_id',
  'rb_clickid',
  's_cid',
  'vero_conv',
  'vero_id',
  'wickedid',
  '_openstat',
  'mibextid',
  'srsltid',
  'epik',
  'ncid',
  'sc_cid',
  'cmpid',
  'trk',
  'trkcampaign',
  'redirect_log_mongo_id',
  'redirect_mongo_id',
  'sb_referer_host',
};

/// Parameters that track on one kind of site only. Elsewhere the same name
/// can mean something the page needs.
const _bySite = <String, Set<String>>{
  'youtube': {'si', 'feature', 'pp'},
  'youtu.be': {'si', 'feature'},
  'spotify': {'si', 'context', 'nd'},
  'instagram': {'igshid', 'igsh', 'img_index'},
  'facebook': {
    'sfnsn',
    'mibextid',
    'rdid',
    'share_url',
    'ref',
    '__tn__',
    '__cft__',
  },
  'twitter': {'s', 't', 'ref_src', 'ref_url'},
  'x.com': {'s', 't', 'ref_src', 'ref_url'},
  'threads': {'xmt', 'slof'},
  'tiktok': {
    '_r',
    '_t',
    'is_from_webapp',
    'sender_device',
    'sender_web_id',
    'share_app_id',
    'share_link_id',
    'u_code',
    'timestamp',
    'tt_from',
    'checksum',
    'utm_campaign',
  },
  'reddit': {'share_id', 'ref', 'ref_source', 'rdt'},
  'linkedin': {
    'trackingid',
    'refid',
    'lipi',
    'licu',
    'trk',
    'midtoken',
    'midsig',
  },
  'amazon': {
    'pd_rd_w',
    'pd_rd_wg',
    'pd_rd_r',
    'pd_rd_i',
    'pf_rd_p',
    'pf_rd_r',
    'pf_rd_s',
    'pf_rd_t',
    'pf_rd_i',
    'pf_rd_m',
    'content-id',
    'ref_',
    'crid',
    'sprefix',
    'qid',
    'sr',
    'dib',
    'dib_tag',
    '_encoding',
    'linkcode',
    'linkid',
    'smid',
    'th',
    'psc',
  },
  'aliexpress': {
    'spm',
    'scm',
    'pvid',
    'algo_pvid',
    'algo_exp_id',
    'aff_platform',
    'aff_trace_key',
    'sk',
    'gatewayadapt',
    'btsid',
    'ws_ab_test',
  },
  'ebay': {
    '_trkparms',
    '_trksid',
    'amdata',
    'mkcid',
    'mkevt',
    'mkrid',
    'campid',
    'toolid',
    'customid',
    'hash',
  },
  'google': {
    'ved',
    'ei',
    'sei',
    'gs_lcp',
    'gs_lp',
    'sclient',
    'oq',
    'uact',
    'sxsrf',
    'rlz',
    'sca_esv',
    'sca_upv',
    'iflsig',
    'source',
    'sourceid',
    'bih',
    'biw',
    'dpr',
    'aqs',
    'gs_l',
  },
  'bing': {
    'form',
    'cvid',
    'pq',
    'sk',
    'sc',
    'qs',
    'sp',
    'ghc',
    'ghsh',
    'ghacc',
    'ghpl',
  },
  'medium': {'source'},
  'substack': {'r', 'triedredirect'},
  // `unlocked_article_code` is a gift link's access, so it stays.
  'nytimes': {'smid', 'smtyp'},
};

bool _tracks(String name, String host) {
  if (name.startsWith('utm_')) return true;
  if (name.startsWith('pk_') || name.startsWith('piwik_')) return true;
  if (_everywhere.contains(name)) return true;
  for (final entry in _bySite.entries) {
    if (_isSite(host, entry.key) && entry.value.contains(name)) return true;
  }
  return false;
}

/// Text fragments added by a share (`#:~:text=` is the reader's own
/// highlight, so it stays); only Google's click tracking is taken out.
bool _tracksFragment(String fragment) =>
    fragment.startsWith('utm_') || fragment.contains('utm_source=');

/// Whether [host] belongs to the site called [site]: `amazon` matches
/// `www.amazon.co.uk`, `youtu.be` matches only itself and its subdomains.
/// A name only counts as the site's own domain when what follows it is a
/// known ending: `com`, `net` or `org`, a country (`de`), or a country's
/// second level (`co.uk`, `com.au`), so `google.example.org` and
/// `google.foo.com` are not Google.
bool _isSite(String host, String site) {
  if (site.contains('.')) return host == site || host.endsWith('.$site');
  final labels = host.split('.');
  final at = labels.lastIndexOf(site);
  if (at < 0 || at == labels.length - 1) return false;
  final ending = labels.sublist(at + 1);
  bool country(String label) => RegExp(r'^[a-z]{2}$').hasMatch(label);
  return switch (ending) {
    [final only] => _endings.contains(only) || country(only),
    [final second, final top] => _secondLevels.contains(second) && country(top),
    _ => false,
  };
}

const _endings = {'com', 'net', 'org'};
const _secondLevels = {
  'co',
  'com',
  'net',
  'org',
  'ne',
  'or',
  'ac',
  'gov',
  'edu',
};

/// Sites that wrap a link to count the click, and which parameter holds the
/// real link.
const _wrappers = <String, List<String>>{
  'google': ['q', 'url'],
  'l.facebook.com': ['u'],
  'lm.facebook.com': ['u'],
  'l.messenger.com': ['u'],
  'l.instagram.com': ['u'],
  'l.threads.net': ['u'],
  'out.reddit.com': ['url'],
  'youtube': ['q'],
  'slack-redir.net': ['url'],
  'steamcommunity.com': ['url'],
  'href.li': [],
  't.umblr.com': ['z'],
  'away.vk.com': ['to'],
  'exit.sc': ['url'],
  'linkedin.com': ['url'],
};

/// [text] with its %-escapes decoded, or as written when they are not
/// UTF-8 (`%FF`).
String _decode(String text, {bool query = false}) {
  try {
    return query ? Uri.decodeQueryComponent(text) : Uri.decodeComponent(text);
  } on FormatException {
    return text;
  } on ArgumentError {
    return text;
  }
}

/// The real link inside a wrapping one, or null.
Uri? _unwrap(Uri uri) {
  final host = uri.host.toLowerCase();
  final path = uri.path;
  for (final entry in _wrappers.entries) {
    if (!_isSite(host, entry.key)) continue;
    // Only their redirect pages, never an ordinary search or video page.
    final redirect = switch (entry.key) {
      'google' => path == '/url',
      'youtube' => path == '/redirect',
      'steamcommunity.com' => path.startsWith('/linkfilter'),
      'linkedin.com' => path.startsWith('/redir/redirect'),
      'href.li' => true,
      _ => true,
    };
    if (!redirect) continue;
    if (entry.key == 'href.li') {
      // https://href.li/?https://example.com: the whole query is the link.
      final inner = Uri.tryParse(_decode(uri.query));
      if (inner != null && _isWeb(inner)) return inner;
      continue;
    }
    final Map<String, String> parameters;
    try {
      parameters = uri.queryParameters;
    } on FormatException {
      // Escapes that are not UTF-8: not a link this page can read.
      continue;
    }
    for (final name in entry.value) {
      final value = parameters[name];
      if (value == null) continue;
      final inner = Uri.tryParse(value);
      if (inner != null && _isWeb(inner)) return inner;
    }
  }
  return null;
}

bool _isWeb(Uri uri) =>
    (uri.scheme == 'https' || uri.scheme == 'http') && uri.host.isNotEmpty;
