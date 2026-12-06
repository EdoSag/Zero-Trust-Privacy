import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../l10n/l10n.dart';
import '../phone/phone_providers.dart';
import '../tools/dns_check.dart';
import '../tools/tools_source.dart';
import 'accounts_page.dart';
import 'alternatives_page.dart';
import 'dns_guide_page.dart';
import 'link_cleaner_page.dart';
import 'photo_check_page.dart';
import 'widgets.dart';

/// Small tools that work on the phone only: photo check, link cleaner, the
/// tracker-blocking DNS guide, friendlier apps and old accounts.
class ToolsPage extends ConsumerWidget {
  const ToolsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final phone = ref.watch(phoneProvider).value;
    final dns = phone == null ? null : privateDnsOf(phone);
    void push(Widget page) => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
    return Scaffold(
      appBar: AppBar(title: Text(l.toolsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
        children: [
          Paragraph(l.toolsIntro),
          const SizedBox(height: ZtSpacing.sm),
          _Tool(
            key: const Key('tools-photo'),
            icon: Icons.image_search,
            title: l.photoTitle,
            subtitle: l.photoToolSub,
            onTap: () => pickAndCheckPhoto(context, ref),
          ),
          _Tool(
            key: const Key('tools-link'),
            icon: Icons.link_off,
            title: l.linkTitle,
            subtitle: l.linkToolSub,
            onTap: () => push(const LinkCleanerPage()),
          ),
          _Tool(
            key: const Key('tools-dns'),
            icon: Icons.dns_outlined,
            title: l.dnsTitle,
            subtitle: dns == null
                ? l.dnsToolSub
                : switch (dns.mode) {
                    PrivateDnsMode.host when dns.service != null =>
                      l.dnsToolBlocking(dns.service!.name),
                    PrivateDnsMode.host => l.dnsToolOwn(dns.host ?? ''),
                    _ => l.dnsToolSub,
                  },
            onTap: () => push(const DnsGuidePage()),
          ),
          _Tool(
            key: const Key('tools-alternatives'),
            icon: Icons.swap_horiz,
            title: l.altTitle,
            subtitle: l.altToolSub,
            onTap: () => push(const AlternativesPage()),
          ),
          _Tool(
            key: const Key('tools-accounts'),
            icon: Icons.person_remove_outlined,
            title: l.closeTitle,
            subtitle: l.closeToolSub,
            onTap: () => push(const AccountsPage()),
          ),
        ],
      ),
    );
  }
}

class _Tool extends StatelessWidget {
  const _Tool({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: ZtSpacing.md,
      vertical: ZtSpacing.xs,
    ),
    child: Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        onTap: onTap,
      ),
    ),
  );
}

/// Takes what was shared to the app for one of the tools and opens that
/// tool: a photo in the photo check, a text in the link cleaner.
Future<void> openSharedTool(BuildContext context, WidgetRef ref) async {
  final source = ref.read(toolsSourceProvider);
  final SharedItem? item;
  try {
    item = await source.takeShared();
  } on Object {
    return;
  }
  if (item == null) return;
  if (!context.mounted) {
    if (item is SharedPhoto) await source.clearPhotos([?item.copy.path]);
    return;
  }
  switch (item) {
    case SharedPhoto(:final copy):
      showPhotoCopy(context, copy);
    case SharedText(:final text):
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => LinkCleanerPage(initialText: text),
        ),
      );
  }
}
