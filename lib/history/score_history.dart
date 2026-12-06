import '../rules/score.dart';

/// The score on one day, kept on the phone with the tracker scan's file.
class ScorePoint {
  const ScorePoint({
    required this.day,
    required this.score,
    required this.open,
    this.findings,
  });

  factory ScorePoint.fromJson(Map<String, Object?> json) => ScorePoint(
    day: json['d'] as String? ?? '',
    score: (json['s'] as num?)?.toInt() ?? 0,
    open: (json['o'] as num?)?.toInt() ?? 0,
    findings: switch (json['f']) {
      final List list => [
        for (final id in list)
          if (id is String) id,
      ],
      _ => null,
    },
  );

  /// The phone's own date, `2026-12-06`.
  final String day;
  final int score;

  /// Findings that counted.
  final int open;

  /// Their ids ([Finding.id]), kept for the monthly report. Left out of
  /// older days that no report looks at.
  final List<String>? findings;

  Map<String, Object?> toJson() => {
    'd': day,
    's': score,
    'o': open,
    if (findings != null) 'f': findings,
  };

  ScorePoint withoutFindings() =>
      ScorePoint(day: day, score: score, open: open);
}

/// `2026-12-06` for [time], in the phone's time.
String dayOf(DateTime time) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${time.year}-${two(time.month)}-${two(time.day)}';
}

/// The score history: one point a day the app was opened, oldest first.
abstract final class ScoreHistory {
  /// Days kept.
  static const keepDays = 400;

  /// Days that keep their finding ids; older days keep them only on the
  /// first day of a month.
  static const detailDays = 62;

  /// [history] with today's point for [report] in it (a later look on the
  /// same day replaces the earlier one), and old days thinned out.
  static List<ScorePoint> record(
    List<ScorePoint> history,
    PrivacyReport report,
    DateTime now,
  ) {
    final today = ScorePoint(
      day: dayOf(now),
      score: report.score,
      open: report.open.length,
      findings: [for (final f in report.open) f.id]..sort(),
    );
    final kept = [
      for (final point in history)
        if (point.day != today.day) point,
      today,
    ]..sort((a, b) => a.day.compareTo(b.day));
    final oldest = dayOf(now.subtract(const Duration(days: keepDays)));
    final detailed = dayOf(now.subtract(const Duration(days: detailDays)));
    final months = <String>{};
    return [
      for (final point in kept)
        if (point.day.compareTo(oldest) > 0)
          point.day.compareTo(detailed) >= 0 ||
                  months.add(point.day.substring(0, 7))
              ? point
              : point.withoutFindings(),
    ];
  }
}

/// What changed in the last month: the score then and now, what was
/// fixed and what is new.
class MonthReport {
  const MonthReport({
    required this.start,
    required this.scoreNow,
    required this.fixed,
    required this.added,
    required this.points,
  });

  /// [history] against [report], from the first day kept in the last 30
  /// days (or, with less history, the first day kept at all). Null when
  /// there is no earlier day to compare with.
  static MonthReport? from(
    List<ScorePoint> history,
    PrivacyReport report,
    DateTime now,
  ) {
    final today = dayOf(now);
    final since = dayOf(now.subtract(const Duration(days: 30)));
    final earlier = [
      for (final point in history)
        if (point.day != today && point.findings != null) point,
    ];
    if (earlier.isEmpty) return null;
    final start = earlier.firstWhere(
      (p) => p.day.compareTo(since) >= 0,
      orElse: () => earlier.last,
    );
    final then = start.findings!.toSet();
    final nowIds = {for (final f in report.open) f.id};
    return MonthReport(
      start: start,
      scoreNow: report.score,
      fixed: then.difference(nowIds).toList()..sort(),
      added: nowIds.difference(then).toList()..sort(),
      points: [
        for (final point in history)
          if (point.day.compareTo(start.day) >= 0 && point.day != today) point,
        ScorePoint(day: today, score: report.score, open: report.open.length),
      ],
    );
  }

  /// The day compared with.
  final ScorePoint start;
  final int scoreNow;

  /// Finding ids that counted then and don't now: fixed, gone with their
  /// app, or marked as fine.
  final List<String> fixed;

  /// Finding ids that count now and didn't then.
  final List<String> added;

  /// The score each day from [start] to today.
  final List<ScorePoint> points;

  int get change => scoreNow - start.score;
}
