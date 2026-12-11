import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../l10n/l10n.dart';
import '../phone/phone_providers.dart';
import '../rules/checklist.dart';
import '../tools/dns_check.dart';
import '../tools/tools_source.dart';
import 'widgets.dart';

/// How to block tracker servers with Android's Private DNS, which keeps the
/// phone's one VPN slot free, and a test of the DNS in use.
class DnsGuidePage extends ConsumerStatefulWidget {
  const DnsGuidePage({super.key});

  @override
  ConsumerState<DnsGuidePage> createState() => _DnsGuidePageState();
}

class _DnsGuidePageState extends ConsumerState<DnsGuidePage> {
  late final AppLifecycleListener _lifecycle;
  bool _testing = false;
  DnsResult? _result;

  @override
  void initState() {
    super.initState();
    // Back from Settings: the new setting shows right away.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.read(phoneProvider.notifier).refresh(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _test() async {
    setState(() {
      _testing = true;
      _result = null;
    });
    DnsResult result;
    try {
      result = DnsResult.from(
        await ref.read(toolsSourceProvider).resolve(dnsTestHosts),
      );
    } on Object {
      result = const DnsResult(verdict: DnsVerdict.offline, answers: []);
    }
    if (mounted) {
      setState(() {
        _testing = false;
        _result = result;
      });
    }
  }

  Future<void> _copy(DnsService service) async {
    await Clipboard.setData(ClipboardData(text: service.host));
    if (mounted) showNote(context, context.l10n.dnsCopied(service.host));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final phone = ref.watch(phoneProvider).value;
    final dns = phone == null ? null : privateDnsOf(phone);
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: Text(l.dnsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
        children: [
          if (dns != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
              child: Card(
                key: const Key('dns-state'),
                child: Padding(
                  padding: const EdgeInsets.all(ZtSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _stateText(l, dns),
                        key: const Key('dns-state-text'),
                        style: theme.textTheme.titleMedium,
                      ),
                      if (dns.vpn) ...[
                        const SizedBox(height: ZtSpacing.sm),
                        Text(
                          l.dnsVpnNote,
                          key: const Key('dns-vpn'),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          SectionTitle(l.dnsWhyTitle),
          Paragraph(l.dnsWhy),
          SectionTitle(l.dnsServicesTitle),
          for (final service in dnsServices)
            ListTile(
              key: Key('dns-service-${service.id}'),
              title: Text(service.name),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      service.host,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                  Text(_serviceText(l, service)),
                ],
              ),
              isThreeLine: true,
              trailing: IconButton(
                key: Key('dns-copy-${service.id}'),
                tooltip: l.dnsCopy,
                icon: const Icon(Icons.copy),
                onPressed: () => _copy(service),
              ),
              onTap: () => openLink(context, ref, Uri.parse(service.site)),
            ),
          Paragraph(l.dnsServicesNote, small: true),
          SectionTitle(l.dnsHowTitle),
          Paragraph(l.dnsHow),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZtSpacing.md,
              vertical: ZtSpacing.sm,
            ),
            child: OutlinedButton(
              key: const Key('dns-open-settings'),
              onPressed: () => openSystemScreen(context, ref, Screens.network),
              child: Text(l.dnsOpenSettings),
            ),
          ),
          SectionTitle(l.dnsTestTitle),
          Paragraph(l.dnsTestIntro),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZtSpacing.md,
              vertical: ZtSpacing.sm,
            ),
            child: FilledButton.icon(
              key: const Key('dns-test'),
              onPressed: _testing ? null : _test,
              icon: _testing
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.network_check),
              label: Text(_testing ? l.dnsTesting : l.dnsTest),
            ),
          ),
          if (result != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
              child: Text(
                switch (result.verdict) {
                  DnsVerdict.blocks => l.dnsResultBlocks(
                    result.blocked,
                    result.answers.length,
                  ),
                  DnsVerdict.partly => l.dnsResultPartly(
                    result.blocked,
                    result.answers.length,
                  ),
                  DnsVerdict.none => l.dnsResultNone,
                  DnsVerdict.offline => l.dnsResultOffline,
                },
                key: const Key('dns-result'),
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (result.verdict != DnsVerdict.offline)
              for (final answer in result.answers)
                ListTile(
                  dense: true,
                  leading: Icon(
                    answer.blocked
                        ? Icons.block
                        : answer.error == 'timeout'
                        ? Icons.hourglass_empty
                        : Icons.check_circle_outline,
                    color: answer.blocked
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                  title: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      answer.host,
                      textAlign: TextAlign.start,
                      style: const TextStyle(fontFamily: 'monospace'),
                    ),
                  ),
                  subtitle: Text(
                    answer.blocked
                        ? l.dnsHostBlocked
                        : answer.error == 'timeout'
                        ? l.dnsHostTimeout
                        : l.dnsHostAnswered,
                  ),
                ),
            Paragraph(l.dnsTestCache, small: true),
          ],
          Paragraph(l.dnsTestPrivacy, small: true),
          const SizedBox(height: ZtSpacing.lg),
        ],
      ),
    );
  }

  String _stateText(AppL10n l, PrivateDns dns) => switch (dns.mode) {
    PrivateDnsMode.off => l.dnsStateOff,
    PrivateDnsMode.automatic => l.dnsStateAutomatic,
    PrivateDnsMode.host when dns.service != null => l.dnsStateService(
      dns.service!.name,
    ),
    PrivateDnsMode.host => l.dnsStateHost('\u2066${dns.host ?? ''}\u2069'),
  };

  String _serviceText(AppL10n l, DnsService service) => switch (service.id) {
    'adguard' => l.dnsAboutAdguard,
    'adguardFamily' => l.dnsAboutAdguardFamily,
    'dns4eu' => l.dnsAboutDns4eu,
    _ => '',
  };
}
