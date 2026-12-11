import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../account/account_overview.dart';
import '../account/account_source.dart';
import '../account/app_protection.dart';
import '../choices/choices.dart';
import '../l10n/l10n.dart';
import 'password_check_page.dart';
import 'settings_page.dart';
import 'texts.dart';
import 'widgets.dart';

/// The ZT account: where it is signed in, what the server keeps for it and
/// what it shares, and what is worth a look. Only the account's own
/// records are asked for, as counts, sizes and dates.
class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key, this.now});

  /// The time "not used for 90 days" goes by; now unless a test sets it.
  final DateTime Function()? now;

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountView {
  const _AccountView({
    required this.signIns,
    required this.overview,
    required this.deletion,
  });

  final List<SignIn> signIns;
  final AccountOverview overview;
  final DateTime? deletion;
}

class _AccountPageState extends ConsumerState<AccountPage> {
  late final AccountSource _source = ref.read(accountSourceProvider);
  _AccountView? _view;
  Object? _error;
  bool _busy = false;

  DateTime get _now => (widget.now ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    ref.invalidate(suiteProtectionProvider);
    try {
      final results = await Future.wait<Object?>([
        _source.signIns(),
        _source.overview(),
        // A missing answer about deletion must not hide the rest.
        _source.deletion().catchError((_) => null),
      ]);
      if (!mounted) return;
      setState(
        () => _view = _AccountView(
          signIns: results[0]! as List<SignIn>,
          overview: results[1]! as AccountOverview,
          deletion: results[2] as DateTime?,
        ),
      );
    } on Object catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<bool> _confirm(String title, String text, String action) async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            key: const Key('account-confirm-cancel'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.accountCancel),
          ),
          TextButton(
            key: const Key('account-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(action),
          ),
        ],
      ),
    );
    return yes ?? false;
  }

  /// Ends [ids] one by one; says how many ended, or why none did.
  Future<void> _end(List<String> ids) async {
    final l = context.l10n;
    setState(() => _busy = true);
    var ended = 0;
    Object? failure;
    for (final id in ids) {
      try {
        if (await _source.endSignIn(id)) ended++;
      } on Object catch (e) {
        failure = e;
      }
    }
    if (!mounted) return;
    setState(() => _busy = false);
    showNote(
      context,
      ended == 0 && failure != null
          ? l.accountEndFailed('$failure')
          : l.accountEnded(ended),
    );
    await _load();
  }

  Future<void> _endOne(SignIn signIn) async {
    final l = context.l10n;
    if (await _confirm(
      l.accountEndTitle,
      l.accountEndText,
      l.accountEndConfirm,
    )) {
      await _end([signIn.id]);
    }
  }

  Future<void> _endOld(List<SignIn> old) async {
    final l = context.l10n;
    if (await _confirm(
      l.accountEndOldTitle,
      l.accountEndText,
      l.accountEndConfirm,
    )) {
      await _end([for (final s in old) s.id]);
    }
  }

  Future<void> _endOthers() async {
    final l = context.l10n;
    if (!await _confirm(
      l.accountEndOthersTitle,
      l.accountEndOthersText,
      l.accountEndOthersConfirm,
    )) {
      return;
    }
    setState(() => _busy = true);
    String note;
    try {
      await _source.endOtherSignIns();
      note = l.accountEndedOthers;
    } on Object catch (e) {
      note = l.accountEndFailed('$e');
    }
    if (!mounted) return;
    setState(() => _busy = false);
    showNote(context, note);
    await _load();
  }

  void _push(Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final view = _view;
    final error = _error;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.accountTile),
        actions: [
          IconButton(
            key: const Key('account-refresh'),
            tooltip: l.tryAgain,
            icon: const Icon(Icons.refresh),
            onPressed: _busy ? null : _load,
          ),
        ],
      ),
      body: view == null && error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(ZtSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.accountLoadFailed('$error'),
                      key: const Key('account-failed'),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: ZtSpacing.md),
                    FilledButton(
                      key: const Key('account-retry'),
                      onPressed: _load,
                      child: Text(l.tryAgain),
                    ),
                  ],
                ),
              ),
            )
          : view == null
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(onRefresh: _load, child: _body(context, l, view)),
    );
  }

  Widget _body(BuildContext context, AppL10n l, _AccountView view) {
    final theme = Theme.of(context);
    final now = _now;
    final kept =
        ref
            .watch(choicesProvider)
            .value
            ?.checked
            .contains(Choices.recoveryKeyKept) ??
        false;
    final findings = accountFindings(
      signIns: view.signIns,
      overview: view.overview,
      now: now,
      recoveryKeyKept: kept,
      deletion: view.deletion,
    );
    final old = [
      for (final s in view.signIns)
        if (!s.current && now.difference(s.lastUsed) >= oldSignIn) s,
    ];
    final overview = view.overview;
    final email = _source.email;
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
      children: [
        if (email != null)
          Paragraph(
            l.accountEmail('\u2066$email\u2069'),
            key: const Key('account-email'),
          ),
        if (findings.isEmpty)
          Paragraph(l.accountAllGood, key: const Key('account-all-good')),
        for (final finding in findings)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZtSpacing.md,
              vertical: ZtSpacing.xs,
            ),
            child: Card(
              key: Key('account-finding-${finding.kind.name}'),
              child: Padding(
                padding: const EdgeInsets.all(ZtSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _finding(l, theme, finding, view, old, kept),
                ),
              ),
            ),
          ),

        SectionTitle(l.accountSignInsTitle(view.signIns.length)),
        Paragraph(l.accountSignInsIntro, small: true),
        for (final signIn in view.signIns)
          ListTile(
            key: Key('account-sign-in-${signIn.id}'),
            leading: Icon(
              signIn.current ? Icons.smartphone : Icons.devices_other,
              color: signIn.current ? theme.colorScheme.primary : null,
            ),
            title: Text(
              signIn.current
                  ? l.accountSignInThis
                  : signIn.app?.name ?? l.accountSignInUnknown,
            ),
            subtitle: Text(
              [
                l.accountSignInDates(
                  dayText(signIn.since.millisecondsSinceEpoch),
                  dayText(signIn.lastUsed.millisecondsSinceEpoch),
                ),
                if (signIn.address != null)
                  l.accountSignInAddress('\u2066${signIn.address}\u2069'),
              ].join('\n'),
            ),
            isThreeLine: signIn.address != null,
            trailing: signIn.current
                ? null
                : IconButton(
                    key: Key('account-end-${signIn.id}'),
                    tooltip: l.accountEnd,
                    icon: const Icon(Icons.logout),
                    onPressed: _busy ? null : () => _endOne(signIn),
                  ),
          ),
        if (view.signIns.any((s) => !s.current))
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: ZtSpacing.md,
              vertical: ZtSpacing.sm,
            ),
            child: OutlinedButton.icon(
              key: const Key('account-end-others'),
              onPressed: _busy ? null : _endOthers,
              icon: const Icon(Icons.logout),
              label: Text(l.accountEndOthers),
            ),
          ),

        SectionTitle(l.accountDataTitle),
        if (overview.apps.isEmpty)
          Paragraph(l.accountDataNone, key: const Key('account-data-none'))
        else ...[
          Paragraph(
            l.accountDataIntro(dataText(overview.bytes)),
            key: const Key('account-data-intro'),
            small: true,
          ),
          for (final app in overview.apps)
            ListTile(
              key: Key('account-data-${app.app}'),
              dense: true,
              title: Text(appTitle(app.app)),
              subtitle: Text(
                [
                  [
                    l.accountItems(app.items),
                    if (app.files > 0) l.accountFiles(app.files),
                    dataText(app.bytes),
                  ].join(', '),
                  if (app.lastChange != null)
                    l.accountLastChange(
                      dayText(app.lastChange!.millisecondsSinceEpoch),
                    ),
                ].join('\n'),
              ),
            ),
        ],

        SectionTitle(l.accountShareTitle),
        if (overview.spaces.isEmpty &&
            overview.invites.isEmpty &&
            overview.locationCircles == 0 &&
            overview.publicLinks == 0)
          Paragraph(l.accountShareNone, key: const Key('account-share-none')),
        for (final (i, space) in overview.spaces.indexed)
          ListTile(
            key: Key('account-space-$i'),
            dense: true,
            leading: const Icon(Icons.group_outlined),
            title: Text(appTitle(space.app)),
            subtitle: Text(
              space.admin
                  ? l.accountSpaceAdmin(space.members)
                  : l.accountSpaceMember(space.members),
            ),
          ),
        for (final (i, invite) in overview.invites.indexed)
          ListTile(
            key: Key('account-invite-$i'),
            dense: true,
            leading: const Icon(Icons.link),
            title: Text(appTitle(invite.app)),
            subtitle: Text(
              invite.answered
                  ? l.accountInviteAnswered
                  : l.accountInviteOpen(
                      dayText(invite.expires.millisecondsSinceEpoch),
                    ),
            ),
          ),
        if (overview.locationCircles > 0)
          ListTile(
            key: const Key('account-location'),
            dense: true,
            leading: const Icon(Icons.place_outlined),
            title: Text(l.accountLocation(overview.locationCircles)),
            subtitle: overview.locationLastSent == null
                ? null
                : Text(
                    l.accountLocationSent(
                      dayText(
                        overview.locationLastSent!.millisecondsSinceEpoch,
                      ),
                    ),
                  ),
          ),
        if (overview.publicLinks > 0) ...[
          SectionTitle(l.accountPublicTitle),
          Paragraph(l.accountPublicText, small: true),
          if (overview.tripLinks.count > 0)
            ListTile(
              key: const Key('account-trip-links'),
              dense: true,
              leading: const Icon(Icons.share_location_outlined),
              title: Text(
                l.accountTripLinks(
                  overview.tripLinks.count,
                  _day(overview.tripLinks.lastEnds),
                ),
              ),
            ),
          if (overview.bookingPages > 0)
            ListTile(
              key: const Key('account-booking'),
              dense: true,
              leading: const Icon(Icons.event_available_outlined),
              title: Text(l.accountBookingPages(overview.bookingPages)),
            ),
          if (overview.polls.count > 0)
            ListTile(
              key: const Key('account-polls'),
              dense: true,
              leading: const Icon(Icons.how_to_vote_outlined),
              title: Text(
                l.accountPolls(
                  overview.polls.count,
                  _day(overview.polls.lastEnds),
                ),
              ),
            ),
        ],

        ..._apps(context, l),

        SectionTitle(l.accountPasswordTitle),
        ListTile(
          key: const Key('account-password-check'),
          leading: const Icon(Icons.password),
          title: Text(l.passwordCheckTile),
          subtitle: Text(l.passwordCheckTileSub),
          onTap: () => _push(const PasswordCheckPage()),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ZtSpacing.md,
            vertical: ZtSpacing.sm,
          ),
          child: OutlinedButton.icon(
            key: const Key('account-settings'),
            onPressed: () => _push(const PrivacySettingsPage()),
            icon: const Icon(Icons.settings_outlined),
            label: Text(l.accountSettings),
          ),
        ),
        const SizedBox(height: ZtSpacing.sm),
        Paragraph(
          l.accountPrivacy,
          key: const Key('account-privacy'),
          small: true,
        ),
        const SizedBox(height: ZtSpacing.lg),
      ],
    );
  }

  /// The other ZT apps on this phone and how each locks.
  List<Widget> _apps(BuildContext context, AppL10n l) {
    final apps = ref.watch(suiteProtectionProvider).value;
    if (apps == null) return const [];
    final theme = Theme.of(context);
    return [
      SectionTitle(l.accountAppsTitle),
      Paragraph(l.accountAppsIntro, key: const Key('account-apps-intro')),
      if (apps.isEmpty)
        Paragraph(l.accountAppsNone, key: const Key('account-apps-none')),
      for (final (app, protection) in apps)
        ListTile(
          key: Key('account-app-${app.appId}'),
          leading: Icon(app.icon, color: app.accent),
          title: Text('ZT ${app.name}'),
          subtitle: Text(protectionText(l, protection)),
          trailing: protection.weak
              ? Icon(
                  Icons.warning_amber_rounded,
                  key: Key('account-app-weak-${app.appId}'),
                  color: theme.colorScheme.error,
                )
              : null,
        ),
      if (apps.any((a) => a.$2.weak))
        Paragraph(
          l.protectWeakHint,
          key: const Key('account-apps-hint'),
          small: true,
        ),
    ];
  }

  String _day(DateTime? time) =>
      time == null ? '' : dayText(time.millisecondsSinceEpoch);

  List<Widget> _finding(
    AppL10n l,
    ThemeData theme,
    AccountFinding finding,
    _AccountView view,
    List<SignIn> old,
    bool kept,
  ) {
    Widget title(String text) => Text(text, style: theme.textTheme.titleMedium);
    Widget text(String text) => Padding(
      padding: const EdgeInsets.only(top: ZtSpacing.sm),
      child: Text(text, style: theme.textTheme.bodyMedium),
    );
    return switch (finding.kind) {
      AccountFindingKind.deletionPending => [
        title(
          l.accountDeletion(dayText(view.deletion!.millisecondsSinceEpoch)),
        ),
        const SizedBox(height: ZtSpacing.sm),
        OutlinedButton(
          key: const Key('account-deletion-settings'),
          onPressed: () => _push(const PrivacySettingsPage()),
          child: Text(l.accountSettings),
        ),
      ],
      AccountFindingKind.oldSignIns => [
        title(l.accountOldSignIns(finding.count)),
        text(l.accountOldSignInsText),
        const SizedBox(height: ZtSpacing.sm),
        FilledButton(
          key: const Key('account-end-old'),
          onPressed: _busy ? null : () => _endOld(old),
          child: Text(l.accountEndOld),
        ),
      ],
      AccountFindingKind.answeredInvites => [
        title(l.accountAnswered(finding.count)),
        text(l.accountAnsweredText),
      ],
      AccountFindingKind.recoveryKey => [
        title(l.accountRecovery),
        text(l.accountRecoveryText),
        CheckboxListTile(
          key: const Key('account-recovery-kept'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: kept,
          title: Text(l.accountRecoveryKept),
          onChanged: (value) => ref
              .read(choicesControllerProvider)
              .setRecoveryKeyKept(value ?? false),
        ),
        OutlinedButton(
          key: const Key('account-recovery-new'),
          onPressed: () => _push(const PrivacySettingsPage()),
          child: Text(l.accountRecoveryNew),
        ),
      ],
      AccountFindingKind.openInvites => [
        title(l.accountOpenInvites(finding.count)),
        text(l.accountOpenInvitesText),
      ],
    };
  }
}

/// How an app is protected, in words: each part that applies, joined.
String protectionText(AppL10n l, AppProtection p) => switch (p.state) {
  ProtectionState.noHook => l.protectUpdate,
  ProtectionState.otherSigner => l.protectOtherKey,
  ProtectionState.noAnswer => l.protectNoAnswer,
  ProtectionState.ok when !p.published => l.protectNotOpened,
  ProtectionState.ok => [
    if (p.stayUnlocked)
      l.protectStaysUnlocked
    else if (p.autoLock == null)
      l.protectNeverLocks
    else if (p.autoLock == Duration.zero)
      l.protectLocksNow
    else
      l.protectLocksAfter(p.autoLock!.inMinutes.clamp(1, 1 << 20)),
    if (p.biometric) l.protectBiometric,
    if (p.screenshotsAllowed == true) l.protectScreenshots,
    if (p.local) l.protectLocal,
  ].join(' · '),
};
