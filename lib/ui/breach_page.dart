import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../breaches/breach.dart';
import '../breaches/breach_providers.dart';
import '../breaches/watched_service.dart';
import '../l10n/l10n.dart';
import 'breach_texts.dart';
import 'widgets.dart';

/// One breach: when it happened, what leaked, what to do, and "I dealt
/// with this".
class BreachPage extends ConsumerWidget {
  const BreachPage({super.key, required this.breach, required this.service});

  /// [Breach.name].
  final String breach;

  /// [WatchedService.id] of the watched service this breach is shown for.
  final String service;

  Future<void> _setHandled(
    BuildContext context,
    WidgetRef ref,
    WatchedService watched,
    bool handled,
  ) async {
    final l = context.l10n;
    try {
      await ref.read(watchControllerProvider).setHandled(watched, [
        breach,
      ], handled);
    } on Object catch (e) {
      if (context.mounted) showNote(context, l.saveFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final watch = ref.watch(breachWatchProvider);
    final watched = watch.service(service);
    Breach? found;
    for (final entry in watch.list?.breaches ?? const <Breach>[]) {
      if (entry.name == breach) found = entry;
    }
    if (found == null) {
      // A list fetched while the page was open no longer has it.
      return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: const EdgeInsets.only(top: ZtSpacing.md),
          child: Paragraph(l.breachGone, key: const Key('breach-gone')),
        ),
      );
    }
    final handled = watched?.handled.contains(breach) ?? false;
    final name = watched?.name ?? found.title;
    final happened = found.breachDate;
    final added = found.addedAt;
    final disclosure = found.disclosureUrl;

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: ZtSpacing.md),
        children: [
          Icon(
            handled ? Icons.check_circle_outline : Icons.gpp_maybe_outlined,
            size: 48,
            color: handled
                ? theme.colorScheme.outline
                : theme.colorScheme.error,
          ),
          const SizedBox(height: ZtSpacing.md),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
            child: Text(
              found.title,
              key: const Key('breach-title'),
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: ZtSpacing.md),
          if (happened != null)
            Paragraph(
              l.breachHappened(dateText(happened)),
              key: const Key('breach-happened'),
            ),
          if (added != null)
            Paragraph(
              l.breachAddedOn(dateText(added.toLocal())),
              key: const Key('breach-added'),
            ),
          if (found.accounts > 0)
            Paragraph(
              l.breachAccounts(countText(l, found.accounts)),
              key: const Key('breach-accounts'),
            ),
          if (!found.verified)
            Paragraph(l.breachUnverified, key: const Key('breach-unverified')),
          if (found.fabricated)
            Paragraph(l.breachFabricated, key: const Key('breach-fabricated')),
          if (found.dataClasses.isNotEmpty) ...[
            SectionTitle(l.breachLeakedTitle),
            Paragraph(leakedText(l, found), key: const Key('breach-leaked')),
          ],
          SectionTitle(l.breachAdviceTitle),
          for (final (index, advice) in adviceFor(l, found, name).indexed)
            Padding(
              key: Key('breach-advice-$index'),
              padding: const EdgeInsets.symmetric(
                horizontal: ZtSpacing.md,
                vertical: ZtSpacing.xs,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.arrow_forward, size: 18),
                  ),
                  const SizedBox(width: ZtSpacing.sm),
                  Expanded(child: Text(advice)),
                ],
              ),
            ),
          if (watched != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ZtSpacing.md,
                ZtSpacing.md,
                ZtSpacing.md,
                0,
              ),
              child: handled
                  ? OutlinedButton(
                      key: const Key('breach-handle'),
                      onPressed: () =>
                          _setHandled(context, ref, watched, false),
                      child: Text(l.breachUnhandle),
                    )
                  : FilledButton(
                      key: const Key('breach-handle'),
                      onPressed: () => _setHandled(context, ref, watched, true),
                      child: Text(l.breachHandle),
                    ),
            ),
          if (found.description.isNotEmpty) ...[
            SectionTitle(l.breachAboutTitle),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
              child: SizedBox(
                width: double.infinity,
                // Written in English whatever the app's language is.
                child: Text(
                  found.description,
                  key: const Key('breach-description'),
                  textDirection: TextDirection.ltr,
                ),
              ),
            ),
            if (!l.localeName.startsWith('en'))
              Paragraph(l.breachEnglishOnly, small: true),
          ],
          if (disclosure != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ZtSpacing.md,
                ZtSpacing.md,
                ZtSpacing.md,
                0,
              ),
              child: OutlinedButton.icon(
                key: const Key('breach-disclosure'),
                onPressed: () => openLink(context, ref, disclosure),
                icon: const Icon(Icons.open_in_new),
                label: Text(l.breachDisclosure),
              ),
            ),
          const SizedBox(height: ZtSpacing.md),
          const BreachSourceLink(key: Key('breach-source')),
        ],
      ),
    );
  }
}
