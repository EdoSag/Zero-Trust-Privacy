import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../alternatives/alternatives.dart';
import '../l10n/l10n.dart';
import '../phone/phone_providers.dart';
import 'widgets.dart';

/// The apps on this phone that have a friendlier one for the same job.
class AlternativesPage extends ConsumerWidget {
  const AlternativesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final phone = ref.watch(phoneProvider).value;
    final found = phone == null ? null : phoneAlternatives(phone);
    return Scaffold(
      appBar: AppBar(title: Text(l.altTitle)),
      body: found == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
              children: [
                Paragraph(l.altIntro),
                if (found.isEmpty)
                  Paragraph(l.altNone, key: const Key('alt-none')),
                for (final entry in found) ...[
                  SectionTitle(
                    l.altFor(
                      entry.app.label.isEmpty
                          ? entry.app.package
                          : entry.app.label,
                    ),
                    key: Key('alt-app-${entry.app.package}'),
                  ),
                  for (final alternative in entry.alternatives)
                    AlternativeTile(
                      alternative,
                      key: Key(
                        'alt-${entry.app.package}-${alternative.package}',
                      ),
                    ),
                ],
                const SizedBox(height: ZtSpacing.lg),
              ],
            ),
    );
  }
}

/// One alternative: its name and what it is known for. Opens its website.
class AlternativeTile extends ConsumerWidget {
  const AlternativeTile(this.alternative, {super.key});

  final Alternative alternative;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ListTile(
      leading: Icon(
        alternative.isZt ? Icons.lock_outline : Icons.apps_outlined,
      ),
      title: Text(alternative.name),
      subtitle: Text(
        [
          for (final trait in alternative.traits) traitText(l, trait),
        ].join(' · '),
      ),
      trailing: const Icon(Icons.open_in_new, size: 18),
      onTap: () => openLink(context, ref, alternative.url),
    );
  }
}

String traitText(AppL10n l, AlternativeTrait trait) => switch (trait) {
  AlternativeTrait.zt => l.altZt,
  AlternativeTrait.openSource => l.altOpenSource,
  AlternativeTrait.noAccount => l.altNoAccount,
  AlternativeTrait.noAds => l.altNoAds,
  AlternativeTrait.endToEnd => l.altEndToEnd,
  AlternativeTrait.offline => l.altOffline,
};
