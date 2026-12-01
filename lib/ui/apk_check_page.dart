import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../apk/apk_check.dart';
import '../apk/apk_source.dart';
import '../l10n/l10n.dart';
import '../phone/system_screens.dart';
import '../rules/finding.dart';
import '../rules/rules.dart';
import '../scan/tracker_list.dart';
import '../scan/tracker_scan.dart';
import '../trackers/tracker_providers.dart';
import 'texts.dart';
import 'trackers_page.dart';
import 'widgets.dart';

/// Opens Android's file picker and, once a file is picked, the page that
/// checks it. Nothing happens when the picker is closed without a file.
///
/// The app stays unlocked while the picker shows, as on a trip to Settings.
/// A file that arrives when the screen that asked for it is gone is
/// deleted, never left behind.
Future<void> pickAndCheckApk(BuildContext context, WidgetRef ref) async {
  final source = ref.read(apkSourceProvider);
  final screens = ref.read(systemScreensProvider);
  final ApkCopy? copy;
  try {
    copy = await screens.whileAway(source.pick);
  } on PlatformException {
    return;
  }
  if (copy == null) return;
  if (!context.mounted) {
    if (copy.file case final file?) unawaited(source.delete(file.path));
    return;
  }
  showApkCopy(context, copy);
}

/// Shows the page for a copied file, or says why there is no copy.
void showApkCopy(BuildContext context, ApkCopy copy) {
  final file = copy.file;
  if (file == null) {
    final l = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (copy.error) {
          ApkCopyError.tooLarge => l.apkTooLarge,
          ApkCopyError.noPicker => l.apkNoPicker,
          _ => l.apkUnreadable,
        }),
      ),
    );
    return;
  }
  Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => ApkCheckPage(file: file)));
}

/// What an APK file holds, before it is installed: who signed it, how it
/// compares with the installed app, the strong access it can ask for, its
/// permissions and the tracker code in it. Read on the phone only; the
/// copy of the file is deleted when the page closes.
class ApkCheckPage extends ConsumerStatefulWidget {
  const ApkCheckPage({super.key, required this.file});

  final ApkFile file;

  @override
  ConsumerState<ApkCheckPage> createState() => _ApkCheckPageState();
}

/// What the tracker scan of the file came to.
class _Scan {
  const _Scan({this.trackers, this.incomplete = false});

  /// Null when none of the file's code could be read.
  final List<Tracker>? trackers;
  final bool incomplete;
}

class _ApkCheckPageState extends ConsumerState<ApkCheckPage> {
  late final ApkSource _source;
  ApkInfo? _info;
  bool _read = false;
  _Scan? _scan;

  @override
  void initState() {
    super.initState();
    _source = ref.read(apkSourceProvider);
    unawaited(_load());
  }

  @override
  void dispose() {
    unawaited(_source.delete(widget.file.path).catchError((_) {}));
    super.dispose();
  }

  Future<void> _load() async {
    ApkInfo? info;
    try {
      info = await _source.read(widget.file.path);
    } on Object {
      info = null;
    }
    if (!mounted) return;
    setState(() {
      _info = info;
      _read = true;
    });
    if (info != null) _scan = await _scanFor(info);
    if (mounted) setState(() {});
  }

  Future<_Scan> _scanFor(ApkInfo info) async {
    try {
      final list = await ref.read(trackerListProvider.future);
      final keepAwake = ref.read(scanActivityProvider);
      keepAwake();
      final result = await ref.read(trackerScannerProvider).scan([
        ScanTarget(info.package, [widget.file.path]),
      ]).first;
      keepAwake();
      if (result.dexFiles == 0) return const _Scan();
      return _Scan(
        trackers: [
          for (final name in result.found)
            if (list.byName[name] case final tracker?) tracker,
        ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase())),
        incomplete: result.errors.isNotEmpty,
      );
    } on Object {
      return const _Scan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final info = _info;
    return Scaffold(
      appBar: AppBar(title: Text(l.apkTitle)),
      body: !_read
          ? _Waiting(l.apkReading)
          : info == null
          ? ListView(
              children: [
                const SizedBox(height: ZtSpacing.lg),
                const Icon(Icons.block, size: 48),
                const SizedBox(height: ZtSpacing.md),
                Paragraph(l.apkNotAnApp, key: const Key('apk-not-an-app')),
                _PhoneOnly(),
              ],
            )
          : _Result(file: widget.file, check: ApkCheck(info), scan: _scan),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(),
        const SizedBox(height: ZtSpacing.md),
        Text(text),
      ],
    ),
  );
}

class _Result extends StatelessWidget {
  const _Result({required this.file, required this.check, this.scan});

  final ApkFile file;
  final ApkCheck check;

  /// Null while the scan is running.
  final _Scan? scan;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final info = check.info;
    final installed = info.installed;
    final named = _permissionLines(l, info.requested);
    final newNamed = permissionNames(l, check.newPermissions);
    final trackers = scan?.trackers;
    final version = info.versionName ?? '${info.versionCode}';

    final notes = <Widget>[
      if (check.keyMatch == KeyMatch.different)
        _Note(
          key: const Key('apk-different-key'),
          icon: Icons.gpp_bad_outlined,
          title: l.apkDifferentKey,
          text: l.apkDifferentKeyWhy(installed?.label ?? info.name),
          warning: true,
        ),
      if (check.keyMatch == KeyMatch.unknown)
        _Note(
          key: const Key('apk-key-unknown'),
          icon: Icons.help_outline,
          title: l.apkKeyUnknown,
          text: l.apkKeyUnknownWhy,
        ),
      if (check.version == VersionMatch.older)
        _Note(
          key: const Key('apk-older'),
          icon: Icons.history,
          title: l.apkOlder,
          text: l.apkOlderWhy(
            installed?.versionName ?? '${installed?.versionCode}',
          ),
          warning: true,
        ),
      if (check.refusedTarget)
        _Note(
          key: const Key('apk-refused-target'),
          icon: Icons.history_toggle_off,
          title: l.apkBuiltFor(androidVersionOf(info.targetSdk)),
          text: l.apkRefusedTargetWhy,
          warning: true,
        ),
      if (check.oldTarget)
        _Note(
          key: const Key('apk-old-target'),
          icon: Rule.oldTarget.icon,
          title: l.apkBuiltFor(androidVersionOf(info.targetSdk)),
          text: Rule.oldTarget.why(l),
        ),
      for (final access in info.access)
        _Note(
          key: Key('apk-access-${access.name}'),
          icon: access.icon,
          title: access.title(l),
          text: access.why(l),
        ),
      if (newNamed.isNotEmpty)
        _Note(
          key: const Key('apk-new-permissions'),
          icon: Icons.add_moderator_outlined,
          title: l.apkNewPermissions,
          text: l.apkNewPermissionsWhy(newNamed.join(', ')),
        ),
      if (trackers != null && trackers.isNotEmpty)
        _Note(
          key: const Key('apk-trackers'),
          icon: Icons.radar,
          title: l.apkTrackers(trackers.length),
          text: l.apkTrackersWhy,
        ),
    ];

    return ListView(
      children: [
        const SizedBox(height: ZtSpacing.md),
        Center(
          child: info.icon == null
              ? AppAvatar(info.name, radius: 32)
              : Image.memory(
                  info.icon!,
                  width: 64,
                  height: 64,
                  key: const Key('apk-icon'),
                ),
        ),
        const SizedBox(height: ZtSpacing.sm),
        _Centered(
          Text(
            info.name,
            key: const Key('apk-name'),
            style: theme.textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        _Centered(
          Text(
            info.package,
            // A technical name reads left to right in Hebrew too.
            textDirection: TextDirection.ltr,
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: ZtSpacing.sm),
        _Centered(
          Text(
            l.apkVersion(_ltr(version)),
            key: const Key('apk-version'),
            textAlign: TextAlign.center,
          ),
        ),
        if (file.name != null)
          _Centered(
            Text(
              l.apkFile(_ltr(file.name!), dataText(file.size)),
              key: const Key('apk-file'),
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        SectionTitle(l.apkNotesTitle),
        if (notes.isEmpty && scan != null)
          Paragraph(l.apkNothingStandsOut, key: const Key('apk-nothing')),
        ...notes,
        if (info.access.isNotEmpty) Paragraph(l.apkAccessNote, small: true),
        if (scan == null)
          Padding(
            padding: const EdgeInsets.all(ZtSpacing.md),
            child: Row(
              key: const Key('apk-scanning'),
              children: [
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: ZtSpacing.md),
                Expanded(child: Text(l.apkScanning)),
              ],
            ),
          ),
        SectionTitle(l.apkInstalledTitle),
        if (installed == null)
          Paragraph(l.apkNotInstalled, key: const Key('apk-not-installed'))
        else ...[
          Paragraph(
            [
              l.apkInstalledVersion(
                installed.versionName ?? '${installed.versionCode}',
              ),
              switch (check.version) {
                VersionMatch.newer => l.apkIsNewer,
                VersionMatch.older => l.apkIsOlder,
                _ => l.apkIsSame,
              },
            ].join(' '),
            key: const Key('apk-installed-version'),
          ),
          Paragraph(switch (check.keyMatch) {
            KeyMatch.same => l.apkSameKey,
            KeyMatch.different => l.apkDifferentKeyShort,
            _ => l.apkKeyUnknownShort,
          }, key: const Key('apk-installed-key')),
          Paragraph(
            check.newPermissions.isEmpty
                ? l.apkNoNewPermissions
                : l.apkNewPermissionCount(check.newPermissions.length),
            key: const Key('apk-installed-permissions'),
          ),
        ],
        SectionTitle(l.apkPermissionsTitle),
        if (info.requested.isEmpty)
          Paragraph(l.apkNoPermissions)
        else ...[
          if (named.isEmpty) Paragraph(l.apkNoNamedPermissions),
          for (final (icon, text) in named)
            ListTile(dense: true, leading: Icon(icon), title: Text(text)),
          ExpansionTile(
            key: const Key('apk-all-permissions'),
            title: Text(l.apkAllPermissions(info.requested.length)),
            children: [
              for (final permission in [...info.requested]..sort())
                ListTile(
                  dense: true,
                  title: Text(
                    permission,
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ],
        SectionTitle(l.appTrackersTitle),
        if (scan == null)
          Paragraph(l.apkScanning)
        else if (trackers == null)
          Paragraph(l.appTrackersUnreadable, key: const Key('apk-unreadable'))
        else if (trackers.isEmpty)
          Paragraph(
            scan!.incomplete ? l.appTrackersIncompleteNone : l.appTrackersNone,
            key: const Key('apk-no-trackers'),
          )
        else ...[
          Paragraph(l.appTrackersFound),
          for (final tracker in trackers)
            ListTile(
              key: Key('apk-tracker-${tracker.id}'),
              dense: true,
              leading: const Icon(Icons.radar),
              title: Text(tracker.name),
              subtitle: Text(tracker.kindsText(l)),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TrackerPage(trackerId: tracker.id),
                ),
              ),
            ),
          if (scan!.incomplete) Paragraph(l.appTrackersIncomplete),
          Paragraph(l.trackersCaveat, small: true),
        ],
        SectionTitle(l.apkKeyTitle),
        if (info.signers == null)
          Paragraph(l.apkKeyNotRead, key: const Key('apk-key-not-read'))
        else ...[
          Paragraph(l.apkKeyWhy),
          for (final (index, key) in info.signers!.current.indexed)
            _Fingerprint(key, index: index),
        ],
        const SizedBox(height: ZtSpacing.md),
        _PhoneOnly(),
      ],
    );
  }

  /// The permissions shown by a plain name, with their icons, in the order
  /// the rest of the app uses.
  static List<(IconData, String)> _permissionLines(
    AppL10n l,
    List<String> requested,
  ) {
    final asked = requested.toSet();
    return [
      for (final access in watchedAccess)
        if (asked.contains(access.permission))
          (access.rule.icon, access.rule.kind(l)),
      for (final permission in watchedPermissions)
        if (permission.permissions.any(asked.contains))
          (permission.icon, permission.name(l)),
    ];
  }
}

/// A file name or version number, kept left to right inside a Hebrew line.
String _ltr(String text) => '\u2066$text\u2069';

class _Centered extends StatelessWidget {
  const _Centered(this.child);

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
    child: Center(child: child),
  );
}

/// One thing worth knowing about the file.
class _Note extends StatelessWidget {
  const _Note({
    super.key,
    required this.icon,
    required this.title,
    required this.text,
    this.warning = false,
  });

  final IconData icon;
  final String title;
  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ListTile(
      leading: Icon(icon, color: warning ? scheme.error : null),
      title: Text(title),
      subtitle: Text(text),
    );
  }
}

/// A signing key's SHA-256 fingerprint, in pairs (AB:CD:…), with a button
/// that copies it.
class _Fingerprint extends StatelessWidget {
  const _Fingerprint(this.hex, {required this.index});

  final String hex;
  final int index;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final pairs = [
      for (var i = 0; i + 1 < hex.length; i += 2) hex.substring(i, i + 2),
    ].join(':');
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ZtSpacing.md,
        0,
        ZtSpacing.xs,
        ZtSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: SelectableText(
              pairs,
              key: Key('apk-fingerprint-$index'),
              textDirection: TextDirection.ltr,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
              ),
            ),
          ),
          IconButton(
            key: Key('apk-copy-$index'),
            tooltip: l.apkKeyCopy,
            icon: const Icon(Icons.copy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: pairs));
              if (!context.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l.apkKeyCopied)));
            },
          ),
        ],
      ),
    );
  }
}

class _PhoneOnly extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        ZtSpacing.md,
        ZtSpacing.sm,
        ZtSpacing.md,
        ZtSpacing.lg,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.phonelink_lock_outlined,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: ZtSpacing.sm),
          Expanded(
            child: Text(
              '${l.apkPhoneOnly} ${l.apkHowToInstall}',
              key: const Key('apk-phone-only'),
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

extension ApkAccessTexts on ApkAccess {
  String title(AppL10n l) => switch (this) {
    ApkAccess.accessibility => l.apkAskAccessibility,
    ApkAccess.notificationAccess => l.apkAskNotifications,
    ApkAccess.deviceAdmin => l.apkAskDeviceAdmin,
    ApkAccess.keyboard => l.apkAskKeyboard,
    ApkAccess.vpn => l.apkAskVpn,
  };

  String why(AppL10n l) => switch (this) {
    ApkAccess.accessibility => Rule.accessibility.why(l),
    ApkAccess.notificationAccess => Rule.notificationAccess.why(l),
    ApkAccess.deviceAdmin => Rule.deviceAdmin.why(l),
    ApkAccess.keyboard => l.apkWhyKeyboard,
    ApkAccess.vpn => l.apkWhyVpn,
  };

  IconData get icon => switch (this) {
    ApkAccess.accessibility => Rule.accessibility.icon,
    ApkAccess.notificationAccess => Rule.notificationAccess.icon,
    ApkAccess.deviceAdmin => Rule.deviceAdmin.icon,
    ApkAccess.keyboard => Icons.keyboard_outlined,
    ApkAccess.vpn => Icons.vpn_lock_outlined,
  };
}
