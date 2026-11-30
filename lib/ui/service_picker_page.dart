import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../breaches/breach.dart';
import '../breaches/breach_providers.dart';
import '../breaches/watched_service.dart';
import '../l10n/l10n.dart';
import 'breach_texts.dart';
import 'widgets.dart';

/// Picks services to watch: the ones with a known breach, by name, or any
/// site the user types.
class ServicePickerPage extends ConsumerStatefulWidget {
  const ServicePickerPage({super.key});

  @override
  ConsumerState<ServicePickerPage> createState() => _ServicePickerPageState();
}

class _ServicePickerPageState extends ConsumerState<ServicePickerPage> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add(String domain, String name) async {
    final l = context.l10n;
    try {
      await ref
          .read(watchControllerProvider)
          .add(domain, name, now: ref.read(breachClockProvider)());
      if (mounted) showNote(context, l.pickerAdded(name));
    } on Object catch (e) {
      if (mounted) showNote(context, l.saveFailed('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final watch = ref.watch(breachWatchProvider);
    final watching = {for (final service in watch.services) service.domain};
    final all = watch.list?.services ?? const <BreachedService>[];
    final query = _query.trim().toLowerCase();
    // What was typed, read as a site: an address pasted whole
    // ("https://www.example.com/") finds its service too.
    final typed = normalDomain(_query);
    final shown = query.isEmpty
        ? all
        : [
            for (final service in all)
              if (service.name.toLowerCase().contains(query) ||
                  service.domain.contains(query) ||
                  (typed != null && sameService(typed, service.domain)))
                service,
          ];
    // A site typed in full that the list does not have can be watched too.
    // Not while the letters so far are the start of a site the list has:
    // "example.c" is on its way to "example.com".
    final custom =
        typed != null &&
            !watching.contains(typed) &&
            !all.any((service) => service.domain.startsWith(typed))
        ? typed
        : null;

    return Scaffold(
      appBar: AppBar(title: Text(l.breachAddServices)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZtSpacing.md,
              ZtSpacing.sm,
              ZtSpacing.md,
              ZtSpacing.sm,
            ),
            child: TextField(
              key: const Key('picker-search'),
              controller: _search,
              autocorrect: false,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.pickerSearch,
              ),
              onChanged: (text) => setState(() => _query = text),
            ),
          ),
          Expanded(
            child: ListView.builder(
              // The intro, the typed site, and "nothing matches" share
              // the first row.
              itemCount: shown.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (query.isEmpty) ...[
                        Paragraph(
                          l.pickerIntro,
                          key: const Key('picker-intro'),
                          small: true,
                        ),
                        const BreachSourceLink(key: Key('picker-source')),
                      ],
                      if (custom != null)
                        ListTile(
                          key: const Key('picker-custom'),
                          leading: const Icon(Icons.add_circle_outline),
                          title: Text(l.pickerCustom(custom)),
                          subtitle: Text(l.pickerCustomSub),
                          onTap: () => _add(custom, custom),
                        ),
                      if (shown.isEmpty && custom == null && query.isNotEmpty)
                        Paragraph(
                          typed != null && watching.contains(typed)
                              ? l.pickerWatching
                              : l.pickerNothing,
                          key: const Key('picker-nothing'),
                        ),
                    ],
                  );
                }
                final service = shown[index - 1];
                final watched = watching.any(
                  (domain) => domain == service.domain,
                );
                return ListTile(
                  key: Key('picker-${service.domain}'),
                  leading: AppAvatar(service.name),
                  title: Text(service.name),
                  subtitle: Text(
                    watched
                        ? l.pickerWatching
                        : '${service.domain} · '
                              '${l.pickerBreaches(service.breaches.length)}',
                  ),
                  trailing: Icon(watched ? Icons.check : Icons.add),
                  enabled: !watched,
                  onTap: () => _add(service.domain, service.name),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
