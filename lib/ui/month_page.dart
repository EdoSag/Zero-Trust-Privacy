import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../daily/daily_check.dart';
import '../history/score_history.dart';
import '../l10n/l10n.dart';
import '../phone/phone_providers.dart';
import '../trackers/tracker_providers.dart';
import 'changes_page.dart';
import 'history_widgets.dart';
import 'widgets.dart';

/// The month in short: the score then and now, what was fixed or went
/// away, what is new, how many changes were noticed in the apps, and the
/// monthly reminder. Worked out on the phone from the history kept there.
class MonthPage extends ConsumerWidget {
  const MonthPage({super.key, this.now});

  /// The day the month ends on; today unless a test sets it.
  final DateTime Function()? now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final report = ref.watch(reportProvider).value;
    final scan = ref.watch(trackerScansProvider);
    final today = (now ?? DateTime.now)();
    final month = report == null
        ? null
        : MonthReport.from(scan.history, report, today);
    final since = today
        .subtract(const Duration(days: 30))
        .millisecondsSinceEpoch;
    final changes = scan.changes.where((c) => c.at >= since).length;
    return Scaffold(
      appBar: AppBar(title: Text(l.monthTile)),
      body: report == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: ZtSpacing.sm),
              children: [
                if (month == null)
                  Paragraph(l.monthNone, key: const Key('month-none'))
                else ...[
                  Paragraph(
                    month.change == 0
                        ? l.monthScoreSame(
                            '\u2066${month.start.day}\u2069',
                            month.scoreNow,
                          )
                        : l.monthScore(
                            '\u2066${month.start.day}\u2069',
                            month.start.score,
                            month.scoreNow,
                          ),
                    key: const Key('month-score'),
                  ),
                  if (month.points.length >= 2)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: ZtSpacing.md,
                        vertical: ZtSpacing.sm,
                      ),
                      child: ScoreLineChart(
                        key: const Key('month-chart'),
                        points: month.points,
                      ),
                    ),
                  if (month.fixed.isEmpty && month.added.isEmpty)
                    Paragraph(
                      l.monthNothingChanged,
                      key: const Key('month-nothing'),
                    ),
                  if (month.fixed.isNotEmpty) ...[
                    SectionTitle(l.monthFixed(month.fixed.length)),
                    for (final id in month.fixed)
                      ListTile(
                        key: Key('month-fixed-$id'),
                        dense: true,
                        leading: Icon(
                          Icons.check_circle_outline,
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(findingIdText(l, id, report.phone)),
                      ),
                    Paragraph(l.monthFixedNote, small: true),
                  ],
                  if (month.added.isNotEmpty) ...[
                    SectionTitle(l.monthAdded(month.added.length)),
                    for (final id in month.added)
                      ListTile(
                        key: Key('month-added-$id'),
                        dense: true,
                        leading: Icon(
                          Icons.error_outline,
                          color: theme.colorScheme.error,
                        ),
                        title: Text(findingIdText(l, id, report.phone)),
                      ),
                  ],
                ],
                const SizedBox(height: ZtSpacing.sm),
                ListTile(
                  key: const Key('month-changes'),
                  leading: const Icon(Icons.update),
                  title: Text(l.monthChanges(changes)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ChangesPage(),
                    ),
                  ),
                ),
                const _ReminderTile(),
                const SizedBox(height: ZtSpacing.sm),
                Paragraph(
                  l.monthPhoneOnly,
                  key: const Key('month-phone-only'),
                  small: true,
                ),
                const SizedBox(height: ZtSpacing.lg),
              ],
            ),
    );
  }
}

class _ReminderTile extends ConsumerWidget {
  const _ReminderTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final daily = ref.watch(dailyCheckProvider).value?.on ?? false;
    final on = ref.watch(checkupReminderProvider).value ?? false;
    return SwitchListTile(
      key: const Key('month-reminder'),
      secondary: const Icon(Icons.event_repeat),
      title: Text(l.checkupSetting),
      subtitle: Text(daily ? l.checkupSettingSub : l.checkupNeedsDaily),
      value: daily && on,
      onChanged: daily
          ? (value) => ref.read(checkupReminderProvider.notifier).set(value)
          : null,
    );
  }
}
