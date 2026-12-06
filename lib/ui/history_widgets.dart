import 'dart:math';

import 'package:flutter/material.dart';

import '../history/score_history.dart';
import '../l10n/l10n.dart';
import '../phone/phone_snapshot.dart';
import '../rules/finding.dart';
import 'texts.dart';

/// The score day by day as a line, 0 at the bottom and 100 at the top,
/// with the first and last day and the lowest and highest score under it.
class ScoreLineChart extends StatelessWidget {
  const ScoreLineChart({super.key, required this.points});

  final List<ScorePoint> points;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scores = [for (final p in points) p.score];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: l.historyRange(
            points.first.day,
            points.last.day,
            scores.reduce(min),
            scores.reduce(max),
          ),
          child: SizedBox(
            height: 120,
            // Time runs left to right, in Hebrew too, like the dates.
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: CustomPaint(
                painter: _LinePainter(
                  scores: scores,
                  line: theme.colorScheme.primary,
                  grid: theme.colorScheme.outlineVariant,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l.historyRange(
            '\u2066${points.first.day}\u2069',
            '\u2066${points.last.day}\u2069',
            scores.reduce(min),
            scores.reduce(max),
          ),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({required this.scores, required this.line, required this.grid});

  final List<int> scores;
  final Color line;
  final Color grid;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final level in const [0, 50, 100]) {
      final y = size.height * (1 - level / 100);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
    if (scores.isEmpty) return;
    final step = scores.length == 1 ? 0.0 : size.width / (scores.length - 1);
    Offset at(int i) =>
        Offset(i * step, size.height * (1 - scores[i].clamp(0, 100) / 100));
    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < scores.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = line
        ..strokeWidth = 2.5
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.drawCircle(at(scores.length - 1), 4, Paint()..color = line);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.scores.join(',') != scores.join(',') ||
      old.line != line ||
      old.grid != grid;
}

/// A finding kept in the history only by its id: its kind, and the app's
/// name when it is still on the phone (its package name when it is not).
String findingIdText(AppL10n l, String id, PhoneSnapshot phone) {
  final colon = id.indexOf(':');
  final ruleName = colon < 0 ? id : id.substring(0, colon);
  final package = colon < 0 ? null : id.substring(colon + 1);
  final rule = Rule.values.where((r) => r.name == ruleName).firstOrNull;
  final kind = rule?.kind(l) ?? ruleName;
  if (package == null) return kind;
  final app = phone.userApps.where((a) => a.package == package).firstOrNull;
  return '$kind: ${app?.label ?? '\u2066$package\u2069'}';
}
