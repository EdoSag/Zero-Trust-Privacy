import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/app_l10n.dart';
import '../rules/score.dart';

/// What the home screen widget shows: the score and how many things are
/// open, never which ones or in which apps. Its words come from the app,
/// in the app's language.
@immutable
class ScoreWidgetView {
  const ScoreWidgetView({
    required this.score,
    required this.title,
    required this.open,
    required this.checked,
  });

  factory ScoreWidgetView.of(AppL10n l, PrivacyReport report, DateTime now) =>
      ScoreWidgetView(
        score: report.score,
        title: l.scoreTitle,
        open: report.open.isEmpty
            ? l.scoreAllGood
            : l.scoreToFix(report.open.length),
        checked: l.widgetChecked(now),
      );

  final int score;
  final String title;
  final String open;
  final String checked;

  Map<String, Object> toMap() => {
    'score': score,
    'title': title,
    'open': open,
    'checked': checked,
  };

  @override
  bool operator ==(Object other) =>
      other is ScoreWidgetView &&
      other.score == score &&
      other.title == title &&
      other.open == open &&
      other.checked == checked;

  @override
  int get hashCode => Object.hash(score, title, open, checked);
}

/// The home screen widget (ScoreWidget.kt).
abstract class ScoreWidgetHost {
  /// Shows [view] on every placed widget, and says whether one took it.
  /// Nothing is kept when no widget is placed.
  Future<bool> show(ScoreWidgetView view);

  /// Back to "open the app to see the score" (after signing out).
  Future<void> clear();
}

class ChannelScoreWidgetHost implements ScoreWidgetHost {
  const ChannelScoreWidgetHost();

  static const _channel = MethodChannel('zt_privacy/widget');

  /// Not on Android (tests, a desktop run): there is no widget.
  Future<bool> _call(String method, [Object? arguments]) async {
    try {
      return await _channel.invokeMethod<bool>(method, arguments) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> show(ScoreWidgetView view) => _call('show', view.toMap());

  @override
  Future<void> clear() => _call('clear');
}

final scoreWidgetHostProvider = Provider<ScoreWidgetHost>(
  (ref) => const ChannelScoreWidgetHost(),
);

/// Sends the widget a view only when it differs from what a placed widget
/// already shows. A view no widget took (none placed yet) is sent again
/// next time, and so is everything after the widget is cleared.
class ScoreWidgetSender {
  ScoreWidgetSender(this._host);

  final ScoreWidgetHost _host;
  ScoreWidgetView? _shown;

  Future<void> show(ScoreWidgetView view) async {
    if (view == _shown) return;
    final took = await _host.show(view);
    _shown = took ? view : null;
  }

  Future<void> clear() async {
    _shown = null;
    await _host.clear();
  }
}

final scoreWidgetProvider = Provider<ScoreWidgetSender>(
  (ref) => ScoreWidgetSender(ref.watch(scoreWidgetHostProvider)),
);
