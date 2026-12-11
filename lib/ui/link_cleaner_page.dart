import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../l10n/l10n.dart';
import '../phone/system_screens.dart';
import '../tools/link_cleaner.dart';
import 'widgets.dart';

/// Takes the tracking parts out of a link pasted here or shared to the app.
/// Nothing is opened or looked up: the link is only read.
class LinkCleanerPage extends ConsumerStatefulWidget {
  const LinkCleanerPage({super.key, this.initialText});

  /// A text shared to the app.
  final String? initialText;

  @override
  ConsumerState<LinkCleanerPage> createState() => _LinkCleanerPageState();
}

class _LinkCleanerPageState extends ConsumerState<LinkCleanerPage> {
  late final TextEditingController _input = TextEditingController(
    text: widget.initialText ?? '',
  );

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || !mounted) return;
    setState(() => _input.text = text);
  }

  Future<void> _copy(String link) async {
    await Clipboard.setData(ClipboardData(text: link));
    if (mounted) showNote(context, context.l10n.linkCopied);
  }

  Future<void> _share(String link) async {
    final l = context.l10n;
    final result = await ref
        .read(systemScreensProvider)
        .share(l.linkTitle, link);
    if (!result.ok && mounted) {
      showNote(context, l.openFailed(result.error ?? ''));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final text = _input.text.trim();
    final link = text.isEmpty ? null : cleanLinkIn(text);
    return Scaffold(
      appBar: AppBar(title: Text(l.linkTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
        children: [
          Paragraph(l.linkIntro),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZtSpacing.md,
              vertical: ZtSpacing.sm,
            ),
            child: TextField(
              key: const Key('link-input'),
              controller: _input,
              minLines: 1,
              maxLines: 5,
              keyboardType: TextInputType.url,
              textDirection: TextDirection.ltr,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: l.linkInputLabel,
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  key: const Key('link-paste'),
                  tooltip: l.linkPaste,
                  icon: const Icon(Icons.content_paste),
                  onPressed: _paste,
                ),
              ),
            ),
          ),
          if (text.isNotEmpty && link == null)
            Paragraph(l.linkNone, key: const Key('link-none')),
          if (link != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
              child: Card(
                key: const Key('link-result'),
                child: Padding(
                  padding: const EdgeInsets.all(ZtSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        link.changed ? l.linkCleaned : l.linkAlreadyClean,
                        key: const Key('link-verdict'),
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: ZtSpacing.sm),
                      // Links read left to right, also on a Hebrew screen.
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: SelectableText(
                          link.cleaned,
                          key: const Key('link-cleaned'),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                      if (link.unwrappedFrom != null) ...[
                        const SizedBox(height: ZtSpacing.sm),
                        Text(
                          l.linkUnwrapped('\u2066${link.unwrappedFrom}\u2069'),
                          key: const Key('link-unwrapped'),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                      if (link.removed.isNotEmpty) ...[
                        const SizedBox(height: ZtSpacing.sm),
                        Text(
                          l.linkRemoved(link.removed.length),
                          style: theme.textTheme.bodySmall,
                        ),
                        for (final part in link.removed)
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              part,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontFamily: 'monospace',
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                      ],
                      const SizedBox(height: ZtSpacing.md),
                      FilledButton.icon(
                        key: const Key('link-copy'),
                        onPressed: () => _copy(link.cleaned),
                        icon: const Icon(Icons.copy),
                        label: Text(l.linkCopy),
                      ),
                      const SizedBox(height: ZtSpacing.sm),
                      OutlinedButton.icon(
                        key: const Key('link-share'),
                        onPressed: () => _share(link.cleaned),
                        icon: const Icon(Icons.share_outlined),
                        label: Text(l.linkShare),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: ZtSpacing.md),
          Paragraph(l.linkPhoneOnly, small: true),
          const SizedBox(height: ZtSpacing.lg),
        ],
      ),
    );
  }
}
