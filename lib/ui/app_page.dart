import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../alternatives/alternatives.dart';
import '../deep/deep_use.dart';
import '../l10n/l10n.dart';
import '../phone/phone_providers.dart';
import '../rules/checklist.dart';
import '../rules/rules.dart';
import 'alternatives_page.dart';
import 'apps_page.dart';
import 'deep_mode_page.dart';
import 'texts.dart';
import 'trackers_page.dart';
import 'widgets.dart';

/// One app: where it came from, when it was last used, what it holds, and
/// what there is to look at.
class AppPage extends ConsumerWidget {
  const AppPage({super.key, required this.package});

  final String package;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final report = ref.watch(reportProvider).value;
    final phone = report?.phone;
    final app = phone?.byPackage[package];
    if (report == null || phone == null || app == null) {
      // Not read yet, or removed while this page was open.
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: report == null
              ? const CircularProgressIndicator()
              : Text(l.nothingToLookAt),
        ),
      );
    }

    final name = app.label.isEmpty ? app.package : app.label;
    final installer = app.installer;
    final lastUsed = phone.lastUsed(package);
    final dataUsed = phone.dataUsed(app);
    final findings = report.forApp(package);
    final scan = report.trackers?.scanOf(app);
    final trackers = report.trackers?.of(app);
    final holds = <(IconData, String)>[
      for (final access in watchedAccess)
        if (holdsAccess(phone, access, app))
          (access.rule.icon, access.rule.kind(l)),
      for (final permission in watchedPermissions)
        if (permission.permissions.any(app.holds))
          (permission.icon, permission.name(l)),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(name)),
      body: ListView(
        children: [
          const SizedBox(height: ZtSpacing.md),
          Center(child: AppAvatar(name, radius: 32)),
          const SizedBox(height: ZtSpacing.sm),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
              child: Text(
                name,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: ZtSpacing.md),
              child: Text(
                app.package,
                // A technical name reads left to right in Hebrew too.
                textDirection: TextDirection.ltr,
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(height: ZtSpacing.md),
          if (app.system) Paragraph(l.appSystem),
          Paragraph(
            installer == null
                ? l.appInstalledFromUnknown
                : l.appInstalledFrom(
                    phone.byPackage[installer]?.label ?? installer,
                  ),
          ),
          if (app.targetSdk > 0)
            Paragraph(l.appBuiltFor(androidVersionOf(app.targetSdk))),
          if (app.firstInstall > 0)
            Paragraph(l.appInstalledOn(dayText(app.firstInstall))),
          if (app.lastUpdate > 0)
            Paragraph(l.appUpdatedOn(dayText(app.lastUpdate))),
          Paragraph(
            lastUsed == null
                ? (phone.usageGranted
                      ? l.lastUsedUnknown
                      : l.lastUsedNeedsAccess)
                : lastUsed > 0
                ? l.appLastUsed(dayText(lastUsed))
                : l.appNotUsed,
            key: const Key('app-last-used'),
          ),
          // With one of the two counts missing, an amount is a floor and
          // zero is "not known": never "no data".
          if (dataUsed != null && (phone.dataCountComplete || dataUsed > 0))
            Paragraph(
              !phone.dataCountComplete
                  ? l.appDataUsedAtLeast(dataText(dataUsed))
                  : dataUsed > 0
                  ? l.appDataUsed(dataText(dataUsed))
                  : l.appNoDataUsed,
              key: const Key('app-data'),
            ),
          if (app.hasIcon == false)
            Paragraph(l.appNoIcon, key: const Key('app-no-icon')),
          SectionTitle(l.appFindingsTitle),
          if (findings.isEmpty) Paragraph(l.appNoFindings),
          for (final finding in findings)
            FindingTile(finding, accepted: report.isAccepted(finding)),
          SectionTitle(l.appTrackersTitle),
          if (trackers == null)
            Paragraph(
              scan == null ? l.appTrackersNotChecked : l.appTrackersUnreadable,
              key: const Key('app-trackers-unknown'),
            )
          else if (trackers.isEmpty)
            scan?.incomplete ?? false
                ? Paragraph(
                    l.appTrackersIncompleteNone,
                    key: const Key('app-trackers-incomplete'),
                  )
                : Paragraph(
                    l.appTrackersNone,
                    key: const Key('app-trackers-none'),
                  )
          else ...[
            Paragraph(l.appTrackersFound),
            for (final tracker in trackers)
              ListTile(
                key: Key('tracker-${tracker.id}'),
                dense: true,
                leading: const Icon(Icons.radar),
                title: Text(tracker.name),
                subtitle: Text(tracker.kindsText(l)),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TrackerPage(
                      trackerId: tracker.id,
                      // The way here was through this app, system or not.
                      withSystemApps: app.system,
                    ),
                  ),
                ),
              ),
            if (scan?.incomplete ?? false)
              Paragraph(
                l.appTrackersIncomplete,
                key: const Key('app-trackers-incomplete'),
              ),
            Paragraph(l.trackersCaveat, small: true),
          ],
          if (alternativesFor(package, {
                for (final other in phone.apps) other.package,
              })
              case final alternatives when alternatives.isNotEmpty) ...[
            SectionTitle(l.appAltTitle, key: const Key('app-alternatives')),
            for (final alternative in alternatives)
              AlternativeTile(alternative),
          ],
          if (ref.watch(deepUseProvider).value case final deep?
              when deep.works && deep.forApp(package).isNotEmpty) ...[
            SectionTitle(l.deepTitle, key: const Key('app-deep')),
            for (final use in deep.forApp(package))
              ListTile(
                key: Key('app-deep-${use.kind.name}'),
                dense: true,
                title: Text(useKindTitle(l, use.kind)),
                subtitle: Text(useText(l, use)),
              ),
          ],
          SectionTitle(l.appHoldsTitle),
          if (holds.isEmpty) Paragraph(l.appHoldsNothing),
          for (final (icon, text) in holds)
            ListTile(dense: true, leading: Icon(icon), title: Text(text)),
          Padding(
            padding: const EdgeInsets.all(ZtSpacing.md),
            child: FilledButton.icon(
              key: const Key('app-open-settings'),
              onPressed: () => openSystemScreen(
                context,
                ref,
                Screens.appDetails,
                package: package,
              ),
              icon: const Icon(Icons.open_in_new),
              label: Text(l.openAppSettings),
            ),
          ),
        ],
      ),
    );
  }
}
