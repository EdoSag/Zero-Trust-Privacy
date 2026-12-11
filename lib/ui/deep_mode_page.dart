import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../deep/deep_use.dart';
import '../l10n/l10n.dart';
import '../phone/phone_providers.dart';
import '../rules/checklist.dart';
import 'app_page.dart';
import 'texts.dart';
import 'widgets.dart';

/// Deep mode: which app last used the camera, microphone, location or
/// contacts, from Android's own record. Before the one-time computer step,
/// how to do it, and Android's own dashboard as the way without one.
class DeepModePage extends ConsumerWidget {
  const DeepModePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final deep = ref.watch(deepUseProvider);
    final phone = ref.watch(phoneProvider).value;
    return Scaffold(
      appBar: AppBar(title: Text(l.deepTitle)),
      body: switch (deep) {
        AsyncData(:final value) when value.works => ListView(
          padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
          children: [
            Paragraph(l.deepIntro),
            for (final kind in UseKind.values) ...[
              SectionTitle(
                useKindTitle(l, kind),
                key: Key('deep-kind-${kind.name}'),
              ),
              if (value.of(kind).isEmpty)
                Paragraph(l.deepNoneOfKind, key: Key('deep-none-${kind.name}')),
              for (final use in value.of(kind))
                ListTile(
                  key: Key('deep-${kind.name}-${use.package}'),
                  leading: AppAvatar(
                    _label(phone?.byPackage[use.package]?.label, use.package),
                  ),
                  title: Text(
                    _label(phone?.byPackage[use.package]?.label, use.package),
                  ),
                  subtitle: Text(useText(l, use)),
                  trailing: use.now
                      ? Icon(
                          Icons.fiber_manual_record,
                          color: Theme.of(context).colorScheme.error,
                          size: 14,
                        )
                      : null,
                  onTap: phone?.byPackage[use.package] == null
                      ? null
                      : () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AppPage(package: use.package),
                          ),
                        ),
                ),
            ],
            const SizedBox(height: ZtSpacing.lg),
          ],
        ),
        AsyncData(:final value) => _SetUp(deep: value),
        AsyncError() => const _SetUp(),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

String _label(String? label, String package) =>
    label == null || label.isEmpty ? package : label;

class _SetUp extends ConsumerWidget {
  const _SetUp({this.deep});

  final DeepUse? deep;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final deep = this.deep;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
      children: [
        Paragraph(l.deepWhy, key: const Key('deep-why')),
        if (deep != null && deep.granted) ...[
          Paragraph(
            l.deepGrantedNoRecord,
            key: const Key('deep-granted-no-record'),
          ),
          if (deep.problem != null) Paragraph(deep.problem!, small: true),
        ],
        SectionTitle(l.deepStepsTitle),
        _Step(1, l.deepStep1),
        _Step(2, l.deepStep2),
        _Step(3, l.deepStep3),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZtSpacing.md,
            vertical: ZtSpacing.xs,
          ),
          child: Card(
            key: const Key('deep-command'),
            child: Padding(
              padding: const EdgeInsets.all(ZtSpacing.sm),
              child: Row(
                children: [
                  Expanded(
                    child: SelectableText(
                      deepModeCommand,
                      // A command reads left to right in Hebrew too.
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('deep-copy'),
                    tooltip: l.deepCopy,
                    icon: const Icon(Icons.copy),
                    onPressed: () async {
                      await Clipboard.setData(
                        const ClipboardData(text: deepModeCommand),
                      );
                      if (context.mounted) showNote(context, l.deepCopied);
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        _Step(4, l.deepStep4),
        Padding(
          padding: const EdgeInsets.all(ZtSpacing.md),
          child: FilledButton.icon(
            key: const Key('deep-check'),
            onPressed: () => ref.invalidate(deepUseProvider),
            icon: const Icon(Icons.refresh),
            label: Text(l.deepCheck),
          ),
        ),
        SectionTitle(l.deepNoComputerTitle),
        Paragraph(l.deepNoComputer),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
          child: OutlinedButton.icon(
            key: const Key('deep-open-privacy'),
            onPressed: () => openSystemScreen(context, ref, Screens.privacy),
            icon: const Icon(Icons.open_in_new),
            label: Text(l.deepOpenPrivacy),
          ),
        ),
        const SizedBox(height: ZtSpacing.lg),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.number, this.text);

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('deep-step-$number'),
    dense: true,
    leading: CircleAvatar(radius: 12, child: Text('$number')),
    title: Text(text),
  );
}

String useKindTitle(AppL10n l, UseKind kind) => switch (kind) {
  UseKind.camera => l.deepCamera,
  UseKind.microphone => l.deepMicrophone,
  UseKind.location => l.deepLocation,
  UseKind.contacts => l.deepContacts,
};

/// "Last used 2026-12-06 14:05 · Android refused it 2026-12-05 09:12".
String useText(AppL10n l, AppUse use) => [
  if (use.now) l.deepNow,
  if (use.lastUsed case final used?) l.deepLast(timeText(used)),
  if (use.lastRefused case final refused?
      when use.lastUsed == null || refused.isAfter(use.lastUsed!))
    l.deepRefused(timeText(refused)),
].join(' · ');

/// A day and time, written the same way in both languages.
String timeText(DateTime time) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '\u2066${dayText(time.millisecondsSinceEpoch)} '
      '${two(time.hour)}:${two(time.minute)}\u2069';
}
