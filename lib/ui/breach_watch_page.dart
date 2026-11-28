import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../breaches/breach.dart';
import '../breaches/breach_providers.dart';
import '../breaches/watched_service.dart';
import '../l10n/l10n.dart';
import 'breach_page.dart';
import 'breach_texts.dart';
import 'password_check_page.dart';
import 'service_picker_page.dart';
import 'texts.dart';
import 'widgets.dart';

void _push(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

/// The line under a watched service's name.
String serviceNote(AppL10n l, BreachWatch watch, WatchedService service) {
  final known = watch.of(service).length;
  final open = watch.openOf(service).length;
  if (open > 0) return l.breachTileOpen(open);
  return known > 0 ? l.breachServiceHandled(known) : l.breachServiceNone;
}

/// Breach watch: which of the services the user picked were breached, and
/// what is left to deal with.
class BreachWatchPage extends ConsumerWidget {
  const BreachWatchPage({super.key});

  Future<void> _fetch(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final worked = await ref.read(breachListProvider.notifier).fetch();
    // A failure is said on the page itself, where it stays.
    if (worked && context.mounted) showNote(context, l.breachUpToDate);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(breachListProvider);
    final watch = ref.watch(breachWatchProvider);
    final list = state.list;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.breachTile),
        actions: [
          if (list != null)
            IconButton(
              key: const Key('breach-refresh'),
              tooltip: l.breachRefresh,
              icon: const Icon(Icons.refresh),
              onPressed: state.busy ? null : () => _fetch(context, ref),
            ),
        ],
      ),
      body: !state.ready
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                const SizedBox(height: ZtSpacing.sm),
                Paragraph(l.breachIntro, key: const Key('breach-intro')),
                if (list == null)
                  ..._start(context, ref, state)
                else
                  ..._watched(context, state, watch, list),
                SectionTitle(l.breachMoreTitle),
                ListTile(
                  key: const Key('breach-password'),
                  leading: const Icon(Icons.password),
                  title: Text(l.passwordCheckTile),
                  subtitle: Text(l.passwordCheckTileSub),
                  onTap: () => _push(context, const PasswordCheckPage()),
                ),
                ListTile(
                  key: const Key('breach-source'),
                  leading: const Icon(Icons.open_in_new),
                  title: Text(l.breachSourceLink),
                  onTap: () => openLink(context, ref, haveIBeenPwned),
                ),
                const SizedBox(height: ZtSpacing.lg),
              ],
            ),
    );
  }

  /// Before the first download: what will happen, and the button for it.
  List<Widget> _start(
    BuildContext context,
    WidgetRef ref,
    BreachListState state,
  ) {
    final l = context.l10n;
    final problem = state.problem;
    return [
      Paragraph(l.breachStartExplain, key: const Key('breach-explain')),
      if (problem != null)
        Paragraph(
          l.breachDownloadFailed(problem),
          key: const Key('breach-problem'),
        ),
      Padding(
        padding: const EdgeInsets.all(ZtSpacing.md),
        child: state.busy
            ? _Busy(l.breachDownloading)
            : FilledButton(
                key: const Key('breach-download'),
                onPressed: () => ref.read(breachListProvider.notifier).fetch(),
                child: Text(l.breachDownload),
              ),
      ),
    ];
  }

  List<Widget> _watched(
    BuildContext context,
    BreachListState state,
    BreachWatch watch,
    BreachList list,
  ) {
    final l = context.l10n;
    final problem = state.problem;
    return [
      if (state.busy)
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZtSpacing.md,
            vertical: ZtSpacing.sm,
          ),
          child: _Busy(l.breachDownloading),
        ),
      if (problem != null && !state.busy)
        Paragraph(
          l.breachRefreshFailed(problem, dayText(state.fetchedAt)),
          key: const Key('breach-problem'),
        ),
      SectionTitle(l.breachOpenTitle),
      if (watch.services.isEmpty)
        Paragraph(l.breachNoServices, key: const Key('breach-no-services'))
      else if (watch.open.isEmpty)
        Paragraph(l.breachNothingOpen, key: const Key('breach-nothing-open')),
      for (final (index, open) in watch.open.indexed)
        ListTile(
          key: Key('breach-open-$index'),
          leading: Icon(
            Icons.gpp_maybe_outlined,
            color: Theme.of(context).colorScheme.error,
          ),
          title: Text(open.breach.title),
          subtitle: Text(
            open.breach.dataClasses.isEmpty
                ? open.service.name
                : l.breachLeaked(leakedText(l, open.breach)),
          ),
          onTap: () => _push(
            context,
            BreachPage(breach: open.breach.name, service: open.service.id),
          ),
        ),
      SectionTitle(l.breachServicesTitle),
      for (final (index, service) in watch.services.indexed)
        ListTile(
          key: Key('breach-service-$index'),
          leading: AppAvatar(service.name),
          title: Text(service.name),
          subtitle: Text(serviceNote(l, watch, service)),
          onTap: () => _push(context, ServicePage(service: service.id)),
        ),
      Padding(
        padding: const EdgeInsets.all(ZtSpacing.md),
        child: OutlinedButton.icon(
          key: const Key('breach-add'),
          onPressed: () => _push(context, const ServicePickerPage()),
          icon: const Icon(Icons.add),
          label: Text(l.breachAddServices),
        ),
      ),
      Paragraph(
        l.breachCredit(list.breaches.length, dayText(state.fetchedAt)),
        key: const Key('breach-credit'),
        small: true,
      ),
    ];
  }
}

class _Busy extends StatelessWidget {
  const _Busy(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Column(
    key: const Key('breach-busy'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(text),
      const SizedBox(height: ZtSpacing.sm),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: const LinearProgressIndicator(minHeight: 6),
      ),
    ],
  );
}

/// One watched service: its known breaches, and the way to stop watching.
class ServicePage extends ConsumerWidget {
  const ServicePage({super.key, required this.service});

  /// [WatchedService.id].
  final String service;

  Future<void> _change(
    BuildContext context,
    Future<void> Function() change,
  ) async {
    final l = context.l10n;
    try {
      await change();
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
    // Removed here or on another phone: nothing left to show.
    if (watched == null) {
      return Scaffold(appBar: AppBar(), body: const SizedBox.shrink());
    }
    final breaches = watch.of(watched);
    final open = watch.openOf(watched);
    return Scaffold(
      appBar: AppBar(title: Text(watched.name)),
      body: ListView(
        children: [
          const SizedBox(height: ZtSpacing.md),
          Center(child: AppAvatar(watched.name, radius: 32)),
          const SizedBox(height: ZtSpacing.sm),
          Text(
            watched.domain,
            key: const Key('service-domain'),
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (breaches.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: ZtSpacing.md),
              child: Paragraph(
                l.serviceNoBreaches(watched.name),
                key: const Key('service-none'),
              ),
            )
          else
            SectionTitle(l.serviceBreachesTitle),
          for (final (index, breach) in breaches.indexed)
            _BreachTile(
              key: Key('service-breach-$index'),
              breach: breach,
              handled: watched.handled.contains(breach.name),
              onTap: () => _push(
                context,
                BreachPage(breach: breach.name, service: watched.id),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(ZtSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (open.isNotEmpty) ...[
                  OutlinedButton(
                    key: const Key('service-handle-all'),
                    onPressed: () => _change(
                      context,
                      () => ref
                          .read(watchControllerProvider)
                          .setHandled(watched, open.map((b) => b.name), true),
                    ),
                    child: Text(l.serviceHandleAll),
                  ),
                  const SizedBox(height: ZtSpacing.sm),
                ],
                TextButton(
                  key: const Key('service-remove'),
                  onPressed: () => _change(context, () async {
                    final navigator = Navigator.of(context);
                    final messenger = ScaffoldMessenger.of(context);
                    final note = l.serviceRemoved(watched.name);
                    await ref.read(watchControllerProvider).remove(watched);
                    navigator.pop();
                    messenger
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(note),
                          duration: const Duration(seconds: 4),
                        ),
                      );
                  }),
                  child: Text(l.serviceRemove),
                ),
              ],
            ),
          ),
          if (breaches.isNotEmpty)
            const BreachSourceLink(key: Key('service-source')),
        ],
      ),
    );
  }
}

class _BreachTile extends StatelessWidget {
  const _BreachTile({
    super.key,
    required this.breach,
    required this.handled,
    required this.onTap,
  });

  final Breach breach;
  final bool handled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final date = breach.breachDate;
    return ListTile(
      leading: Icon(
        handled ? Icons.check_circle_outline : Icons.gpp_maybe_outlined,
        color: handled ? scheme.outline : scheme.error,
      ),
      title: Text(breach.title),
      subtitle: Text(
        [
          handled ? l.breachStateHandled : l.breachStateOpen,
          if (date != null) dateText(date),
        ].join(' · '),
      ),
      onTap: onTap,
    );
  }
}
