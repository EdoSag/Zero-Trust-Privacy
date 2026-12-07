import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../accounts/letter.dart';
import '../l10n/l10n.dart';
import '../phone/phone_providers.dart';
import '../phone/system_screens.dart';
import '../rules/finding.dart';
import '../ui/texts.dart';
import '../ui/widgets.dart';

/// A task handed to ZT Tasks: its editor opens filled in, and nothing is
/// saved until the person taps Save there.
class TaskDraft {
  const TaskDraft({required this.title, required this.notes, this.due});

  final String title;
  final String notes;

  /// The day it is due, or none.
  final DateTime? due;

  /// [due] as ZT Tasks reads it: `yyyy-MM-dd`.
  String? get dueDay => due == null
      ? null
      : '${due!.year.toString().padLeft(4, '0')}-'
            '${due!.month.toString().padLeft(2, '0')}-'
            '${due!.day.toString().padLeft(2, '0')}';
}

/// Opens ZT Tasks' editor with a [TaskDraft]. False when it couldn't.
abstract interface class TasksHandoff {
  Future<bool> add(TaskDraft draft);
}

/// The Android side (`TasksHandoff.kt`): a text share sent only to ZT
/// Tasks, with the due day as `bz.zerotrust.extra.DUE`.
class ChannelTasksHandoff implements TasksHandoff {
  const ChannelTasksHandoff([
    this._channel = const MethodChannel('zt_privacy/tasks'),
  ]);

  final MethodChannel _channel;

  @override
  Future<bool> add(TaskDraft draft) async {
    try {
      return await _channel.invokeMethod<bool>('add', {
            'subject': draft.title,
            'text': draft.notes,
            'due': draft.dueDay,
          }) ??
          false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}

final tasksHandoffProvider = Provider<TasksHandoff>(
  (ref) => const ChannelTasksHandoff(),
);

/// The time a new task's day is counted from.
final tasksClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// ZT Tasks is on this phone: only then are its buttons shown.
final tasksInstalledProvider = Provider<bool>(
  (ref) =>
      ref
          .watch(phoneProvider)
          .value
          ?.byPackage
          .containsKey(ZtSuite.tasks.androidPackage) ??
      false,
);

/// "Fix later" on [finding]: due a week from [now], so ZT Tasks reminds.
TaskDraft fixLaterDraft(AppL10n l, Finding finding, DateTime now) => TaskDraft(
  title: finding.title(l),
  notes: '${finding.rule.why(l)}\n${l.fixLaterNotes}',
  due: DateTime(now.year, now.month, now.day + 7),
);

/// A reminder to look for [input.service]'s answer to a letter sent on
/// [sentOn]: the GDPR's one month, or 30 days under another law or none.
TaskDraft letterReminderDraft(AppL10n l, LetterInput input, DateTime sentOn) {
  final day = DateTime(sentOn.year, sentOn.month, sentOn.day);
  return TaskDraft(
    title: l.letterReminderTitle(input.service),
    notes: input.kind == LetterKind.copy
        ? l.letterReminderNotesCopy(input.service)
        : l.letterReminderNotesDelete(input.service),
    due: input.law == LetterLaw.gdpr
        ? oneMonthAfter(day)
        : DateTime(day.year, day.month, day.day + 30),
  );
}

/// The same day a month after [day], or that month's last day when it is
/// shorter (31 January to 28 or 29 February).
DateTime oneMonthAfter(DateTime day) {
  final lastDay = DateTime(day.year, day.month + 2, 0).day;
  return DateTime(
    day.year,
    day.month + 1,
    day.day > lastDay ? lastDay : day.day,
  );
}

/// Hands [draft] to ZT Tasks, keeping this app unlocked while ZT Tasks is
/// in front, and says so when ZT Tasks didn't open.
Future<void> addToTasks(
  BuildContext context,
  WidgetRef ref,
  TaskDraft draft,
) async {
  final l = context.l10n;
  final handoff = ref.read(tasksHandoffProvider);
  final ok = await ref
      .read(systemScreensProvider)
      .handOff(() => handoff.add(draft));
  if (!ok && context.mounted) showNote(context, l.tasksNotOpened);
}
