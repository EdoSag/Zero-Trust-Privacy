/// The tracker-blocking DNS guide: services that can be set as Android's
/// Private DNS and block tracker names, and the test that shows whether the
/// one in use blocks them.
///
/// Private DNS keeps the phone's single VPN slot free, unlike a blocking app
/// that works as a VPN. It blocks names, so it cannot see inside an app; it
/// still stops an app from finding the servers of most tracker companies.
library;

import '../phone/phone_snapshot.dart';

/// A service that blocks trackers by name and works as Android's Private
/// DNS without an account.
class DnsService {
  const DnsService({
    required this.id,
    required this.name,
    required this.host,
    required this.site,
  });

  /// Used for the service's texts: what it blocks, who runs it.
  final String id;
  final String name;

  /// What goes into Android's "Private DNS provider hostname".
  final String host;
  final String site;
}

/// Checked on the services' own pages on 2026-12-06. Mullvad's public DNS,
/// often named for this, closed on 2 November 2026 and is left out.
const dnsServices = [
  DnsService(
    id: 'adguard',
    name: 'AdGuard DNS',
    host: 'dns.adguard-dns.com',
    site: 'https://adguard-dns.io/public-dns.html',
  ),
  DnsService(
    id: 'adguardFamily',
    name: 'AdGuard DNS Family',
    host: 'family.adguard-dns.com',
    site: 'https://adguard-dns.io/public-dns.html',
  ),
  DnsService(
    id: 'dns4eu',
    name: 'DNS4EU',
    host: 'noads.joindns4.eu',
    site: 'https://www.joindns4.eu',
  ),
];

/// Names of tracker and advertising servers that blocking services refuse.
/// Each belongs to a different company, so one service missing one of them
/// does not decide the result.
const dnsTrackerHosts = [
  'googleads.g.doubleclick.net',
  'app-measurement.com',
  'api.mixpanel.com',
  'app.adjust.com',
  'an.facebook.com',
];

/// A name every service answers: if this fails too, the phone has no
/// working DNS at the moment and the test says nothing about blocking.
const dnsControlHost = 'zerotrust.bz';

/// How the phone's DNS answered one name.
class DnsAnswer {
  const DnsAnswer({required this.host, this.addresses = const [], this.error});

  factory DnsAnswer.fromMap(Map<Object?, Object?> map) => DnsAnswer(
    host: map['host'] as String? ?? '',
    addresses: ((map['addresses'] as List?) ?? const []).cast<String>(),
    error: map['error'] as String?,
  );

  final String host;
  final List<String> addresses;

  /// noAnswer (no such name) or timeout.
  final String? error;

  /// Blocking services answer a blocked name with no address, or with an
  /// address that leads nowhere (0.0.0.0, ::, or the phone itself).
  bool get blocked =>
      error == 'noAnswer' ||
      (error == null && addresses.isNotEmpty && addresses.every(_nowhere)) ||
      (error == null && addresses.isEmpty);

  bool get answered => error == null && addresses.any((a) => !_nowhere(a));
}

bool _nowhere(String address) {
  final a = address.toLowerCase();
  return a == '0.0.0.0' ||
      a == '::' ||
      a == '0:0:0:0:0:0:0:0' ||
      a.startsWith('127.') ||
      a == '::1' ||
      a == '0:0:0:0:0:0:0:1';
}

/// What the test came to.
enum DnsVerdict {
  /// Most tracker names were refused: blocking works.
  blocks,

  /// Some were refused, most were answered.
  partly,

  /// Every tracker name was answered: nothing is blocked.
  none,

  /// The control name failed too: no DNS right now, so nothing can be told.
  offline,
}

class DnsResult {
  const DnsResult({required this.verdict, required this.answers});

  factory DnsResult.from(List<DnsAnswer> answers) {
    final control = answers.where((a) => a.host == dnsControlHost);
    final trackers = answers.where((a) => a.host != dnsControlHost).toList();
    if (control.isEmpty || !control.first.answered || trackers.isEmpty) {
      return DnsResult(verdict: DnsVerdict.offline, answers: trackers);
    }
    // A timeout is neither blocked nor answered: it is left out of the
    // count rather than guessed.
    final told = trackers.where((a) => a.error != 'timeout').toList();
    final blocked = told.where((a) => a.blocked).length;
    final verdict = told.isEmpty
        ? DnsVerdict.offline
        : blocked * 2 > told.length
        ? DnsVerdict.blocks
        : blocked > 0
        ? DnsVerdict.partly
        : DnsVerdict.none;
    return DnsResult(verdict: verdict, answers: trackers);
  }

  final DnsVerdict verdict;

  /// The tracker names, in the order they were asked.
  final List<DnsAnswer> answers;

  int get blocked => answers.where((a) => a.blocked).length;
}

/// The names the test asks for: the trackers, then the control.
List<String> get dnsTestHosts => [...dnsTrackerHosts, dnsControlHost];

/// The service in [dnsServices] whose host Android reports as the Private
/// DNS in use, if any.
DnsService? dnsServiceFor(String? host) {
  if (host == null) return null;
  final h = host.trim().toLowerCase();
  for (final service in dnsServices) {
    if (service.host == h) return service;
  }
  return null;
}

/// How Android's Private DNS is set.
enum PrivateDnsMode {
  /// Switched off: lookups go to the network's own DNS, readable on the
  /// way.
  off,

  /// "Automatic": encrypted when the network's DNS allows it; blocks
  /// nothing.
  automatic,

  /// A service picked by name.
  host,
}

class PrivateDns {
  const PrivateDns({
    required this.mode,
    this.host,
    this.active = false,
    this.vpn = false,
  });

  final PrivateDnsMode mode;

  /// The service's name, in host mode.
  final String? host;

  /// Android says lookups go through Private DNS right now.
  final bool active;

  /// A VPN is on, which may answer lookups itself.
  final bool vpn;

  DnsService? get service => dnsServiceFor(host);
}

/// Private DNS as the phone reported it.
PrivateDns privateDnsOf(PhoneSnapshot phone) {
  final mode = phone.fact('global.private_dns_mode');
  final server =
      phone.fact('network.privateDnsServer') ??
      phone.fact('global.private_dns_specifier');
  final active = phone.flag('network.privateDnsActive') ?? false;
  final vpn = phone.flag('network.vpnActive') ?? false;
  final named = server != null && server.trim().isNotEmpty;
  return PrivateDns(
    mode: mode == 'off'
        ? PrivateDnsMode.off
        : mode == 'hostname' || (named && mode != 'opportunistic')
        ? PrivateDnsMode.host
        : PrivateDnsMode.automatic,
    host: named ? server.trim() : null,
    active: active,
    vpn: vpn,
  );
}
