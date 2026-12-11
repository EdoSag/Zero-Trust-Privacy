import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../accounts/account_list.dart';
import '../accounts/letter.dart';
import '../breaches/watched_service.dart';
import '../l10n/l10n.dart';
import '../phone/system_screens.dart';
import '../tasks/tasks_handoff.dart';
import 'widgets.dart';

/// Old accounts: where and how to close one (JustDeleteMe's list), and
/// letters asking a service for a copy of the data or to delete it.
class AccountsPage extends ConsumerStatefulWidget {
  const AccountsPage({super.key});

  @override
  ConsumerState<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends ConsumerState<AccountsPage> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final list = ref.watch(accountListProvider).value;
    final watched =
        ref.watch(watchedServicesProvider).value ?? const <WatchedService>[];
    final query = _search.text.trim();
    return Scaffold(
      appBar: AppBar(title: Text(l.closeTitle)),
      body: list == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
              children: [
                Paragraph(l.closeIntro),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: ZtSpacing.md,
                    vertical: ZtSpacing.sm,
                  ),
                  child: TextField(
                    key: const Key('close-search'),
                    controller: _search,
                    decoration: InputDecoration(
                      labelText: l.closeSearch,
                      prefixIcon: const Icon(Icons.search),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                if (query.isEmpty) ...[
                  SectionTitle(l.closeWatched),
                  if (watched.isEmpty)
                    Paragraph(
                      l.closeWatchedNone,
                      key: const Key('close-watched-none'),
                    ),
                  for (final service in watched)
                    switch (list.forDomain(service.domain)) {
                      final site? => _SiteTile(
                        site,
                        key: Key('close-watched-${service.domain}'),
                        onTap: () => _open(AccountSitePage(site: site)),
                      ),
                      null => ListTile(
                        key: Key('close-watched-${service.domain}'),
                        leading: const Icon(Icons.help_outline),
                        title: Text(service.name),
                        subtitle: Text(l.closeNotListed),
                        onTap: () => _open(LetterPage(service: service.name)),
                      ),
                    },
                ] else ...[
                  for (final site in list.search(query))
                    _SiteTile(
                      site,
                      key: Key('close-result-${site.name}'),
                      onTap: () => _open(AccountSitePage(site: site)),
                    ),
                  if (list.search(query).isEmpty)
                    Paragraph(
                      l.closeNoResults,
                      key: const Key('close-no-results'),
                    ),
                  ListTile(
                    key: const Key('close-write-any'),
                    leading: const Icon(Icons.edit_note),
                    title: Text(l.closeWriteTo(query)),
                    onTap: () => _open(LetterPage(service: query)),
                  ),
                ],
                const SizedBox(height: ZtSpacing.md),
                Paragraph(l.closeCredit, small: true),
                const SizedBox(height: ZtSpacing.lg),
              ],
            ),
    );
  }
}

class _SiteTile extends StatelessWidget {
  const _SiteTile(this.site, {super.key, required this.onTap});

  final AccountSite site;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ListTile(
      leading: Icon(
        difficultyIcon(site.difficulty),
        color: difficultyColor(context, site.difficulty),
      ),
      title: Text(site.name),
      subtitle: Text(difficultyText(l, site.difficulty)),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

/// One service: how hard closing it is, how, the page, and a letter.
class AccountSitePage extends ConsumerWidget {
  const AccountSitePage({super.key, required this.site});

  final AccountSite site;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final hebrew = Localizations.localeOf(context).languageCode == 'he';
    final notes = hebrew ? (site.notesHe ?? site.notes) : site.notes;
    final page = site.page;
    return Scaffold(
      appBar: AppBar(title: Text(site.name)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
        children: [
          ListTile(
            key: const Key('close-difficulty'),
            leading: Icon(
              difficultyIcon(site.difficulty),
              color: difficultyColor(context, site.difficulty),
            ),
            title: Text(difficultyText(l, site.difficulty)),
          ),
          if (notes != null) ...[
            SectionTitle(l.closeNotes),
            Paragraph(notes, key: const Key('close-notes')),
            if (hebrew && site.notesHe == null)
              Paragraph(l.closeNotesEnglish, small: true),
          ],
          if (page != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                ZtSpacing.md,
                ZtSpacing.md,
                ZtSpacing.md,
                0,
              ),
              child: FilledButton.icon(
                key: const Key('close-open-page'),
                onPressed: () => openLink(context, ref, page),
                icon: const Icon(Icons.open_in_new),
                label: Text(l.closeOpenPage),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(ZtSpacing.md),
            child: OutlinedButton.icon(
              key: const Key('close-letter'),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      LetterPage(service: site.name, email: site.email),
                ),
              ),
              icon: const Icon(Icons.edit_note),
              label: Text(l.closeLetter),
            ),
          ),
        ],
      ),
    );
  }
}

/// A letter asking [service] for a copy of the data or to delete it, in
/// English or Hebrew, under the GDPR, Israel's law, or none.
class LetterPage extends ConsumerStatefulWidget {
  const LetterPage({super.key, required this.service, this.email, this.today});

  final String service;

  /// The service's address for such requests, when the list has one.
  final String? email;
  final DateTime? today;

  @override
  ConsumerState<LetterPage> createState() => _LetterPageState();
}

class _LetterPageState extends ConsumerState<LetterPage> {
  late LetterInput _input = LetterInput(service: widget.service);
  bool _languageSet = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_languageSet) {
      _languageSet = true;
      final hebrew = Localizations.localeOf(context).languageCode == 'he';
      _input = _input.copyWith(hebrew: hebrew);
    }
  }

  void _set(LetterInput input) => setState(() => _input = input);

  Letter get _letter => writeLetter(_input, widget.today ?? DateTime.now());

  Future<void> _copy() async {
    await Clipboard.setData(ClipboardData(text: _letter.text));
    if (mounted) showNote(context, context.l10n.letterCopied);
  }

  Future<void> _share() async {
    final letter = _letter;
    await ref.read(systemScreensProvider).share(letter.subject, letter.body);
  }

  Future<void> _email(String address) async {
    final letter = _letter;
    final uri = Uri.parse(
      'mailto:$address?subject=${Uri.encodeComponent(letter.subject)}'
      '&body=${Uri.encodeComponent(letter.body)}',
    );
    await openLink(context, ref, uri);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final letter = _letter;
    final email = widget.email;
    Widget chips<T>(
      String key,
      T value,
      Map<T, String> options,
      void Function(T) pick,
    ) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ZtSpacing.md,
        vertical: ZtSpacing.xs,
      ),
      child: Wrap(
        key: Key(key),
        spacing: ZtSpacing.sm,
        runSpacing: ZtSpacing.xs,
        children: [
          for (final MapEntry(key: option, value: label) in options.entries)
            ChoiceChip(
              key: Key('$key-$option'),
              label: Text(label),
              selected: option == value,
              onSelected: (_) => pick(option),
            ),
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.letterTitle(widget.service))),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
        children: [
          chips('letter-kind', _input.kind, {
            LetterKind.copy: l.letterKindCopy,
            LetterKind.delete: l.letterKindDelete,
          }, (kind) => _set(_input.copyWith(kind: kind))),
          chips('letter-law', _input.law, {
            LetterLaw.gdpr: l.letterLawGdpr,
            LetterLaw.israel: l.letterLawIsrael,
            LetterLaw.none: l.letterLawNone,
          }, (law) => _set(_input.copyWith(law: law))),
          chips('letter-language', _input.hebrew, {
            false: l.letterEnglish,
            true: l.letterHebrew,
          }, (hebrew) => _set(_input.copyWith(hebrew: hebrew))),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZtSpacing.md,
              vertical: ZtSpacing.xs,
            ),
            child: TextField(
              key: const Key('letter-name'),
              decoration: InputDecoration(labelText: l.letterName),
              onChanged: (name) => _set(_input.copyWith(name: name)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZtSpacing.md,
              vertical: ZtSpacing.xs,
            ),
            child: TextField(
              key: const Key('letter-account'),
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: l.letterAccount),
              onChanged: (account) => _set(_input.copyWith(account: account)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(ZtSpacing.md),
            child: Card(
              key: const Key('letter-preview'),
              child: Padding(
                padding: const EdgeInsets.all(ZtSpacing.md),
                child: Directionality(
                  textDirection: _input.hebrew
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: SelectableText(
                    letter.text,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ),
            ),
          ),
          if (_input.law == LetterLaw.gdpr)
            Paragraph(l.letterGdprNote, small: true),
          if (_input.law == LetterLaw.israel)
            Paragraph(l.letterIsraelNote, small: true),
          Paragraph(l.letterNotAdvice, small: true),
          Padding(
            padding: const EdgeInsets.all(ZtSpacing.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ZtSpacing.sm,
              children: [
                if (email != null)
                  FilledButton.icon(
                    key: const Key('letter-email'),
                    onPressed: () => _email(email),
                    icon: const Icon(Icons.mail_outline),
                    label: Text(l.letterEmail(email)),
                  ),
                OutlinedButton.icon(
                  key: const Key('letter-share'),
                  onPressed: _share,
                  icon: const Icon(Icons.share),
                  label: Text(l.letterShare),
                ),
                OutlinedButton.icon(
                  key: const Key('letter-copy'),
                  onPressed: _copy,
                  icon: const Icon(Icons.copy),
                  label: Text(l.letterCopy),
                ),
                if (ref.watch(tasksInstalledProvider))
                  OutlinedButton.icon(
                    key: const Key('letter-remind'),
                    onPressed: () => addToTasks(
                      context,
                      ref,
                      letterReminderDraft(
                        l,
                        _input,
                        widget.today ?? ref.read(tasksClockProvider)(),
                      ),
                    ),
                    icon: const Icon(Icons.add_task),
                    label: Text(l.letterRemindButton),
                  ),
              ],
            ),
          ),
          if (ref.watch(tasksInstalledProvider))
            Paragraph(
              _input.law == LetterLaw.gdpr
                  ? l.letterRemindHintGdpr
                  : l.letterRemindHintOther,
              key: const Key('letter-remind-hint'),
              small: true,
            ),
        ],
      ),
    );
  }
}

String difficultyText(AppL10n l, CloseDifficulty d) => switch (d) {
  CloseDifficulty.easy => l.closeEasy,
  CloseDifficulty.medium => l.closeMedium,
  CloseDifficulty.hard => l.closeHard,
  CloseDifficulty.limited => l.closeLimited,
  CloseDifficulty.impossible => l.closeImpossible,
  CloseDifficulty.unknown => l.closeUnknown,
};

IconData difficultyIcon(CloseDifficulty d) => switch (d) {
  CloseDifficulty.easy => Icons.check_circle_outline,
  CloseDifficulty.medium => Icons.timelapse,
  CloseDifficulty.hard || CloseDifficulty.limited => Icons.warning_amber,
  CloseDifficulty.impossible => Icons.block,
  CloseDifficulty.unknown => Icons.help_outline,
};

Color? difficultyColor(BuildContext context, CloseDifficulty d) {
  final scheme = Theme.of(context).colorScheme;
  return switch (d) {
    CloseDifficulty.easy => scheme.primary,
    CloseDifficulty.hard ||
    CloseDifficulty.limited ||
    CloseDifficulty.impossible => scheme.error,
    _ => null,
  };
}
