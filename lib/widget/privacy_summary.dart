import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../rules/score.dart';

/// The score and how many things are open, handed to other ZT apps on this
/// phone (ZT Quests, ZT Family) through `PrivacySummary.kt`: never which
/// findings or which apps. Kept on the phone only.
abstract interface class PrivacySummaryHost {
  Future<void> publish({
    required int score,
    required int open,
    required DateTime checkedAt,
  });

  Future<void> clear();
}

class ChannelPrivacySummaryHost implements PrivacySummaryHost {
  const ChannelPrivacySummaryHost();

  static const _channel = MethodChannel('zt_privacy/summary');

  Future<void> _call(String method, [Object? arguments]) async {
    try {
      await _channel.invokeMethod<bool>(method, arguments);
    } on MissingPluginException {
      // Not on Android: no other ZT app to tell.
    } on PlatformException {
      // Told again the next time the score is worked out.
    }
  }

  @override
  Future<void> publish({
    required int score,
    required int open,
    required DateTime checkedAt,
  }) => _call('publish', {
    'score': score,
    'open': open,
    'checkedAt': checkedAt.millisecondsSinceEpoch,
  });

  @override
  Future<void> clear() => _call('clear');
}

final privacySummaryHostProvider = Provider<PrivacySummaryHost>(
  (ref) => const ChannelPrivacySummaryHost(),
);

/// Publishes a report's score and open count, once per change and day.
class PrivacySummarySender {
  PrivacySummarySender(this._host);

  final PrivacySummaryHost _host;
  String? _sent;

  Future<void> publish(PrivacyReport report, DateTime now) async {
    final key =
        '${report.score}/${report.open.length}/'
        '${now.year}-${now.month}-${now.day}';
    if (key == _sent) return;
    _sent = key;
    await _host.publish(
      score: report.score,
      open: report.open.length,
      checkedAt: now,
    );
  }

  Future<void> clear() async {
    _sent = null;
    await _host.clear();
  }
}

final privacySummaryProvider = Provider<PrivacySummarySender>(
  (ref) => PrivacySummarySender(ref.watch(privacySummaryHostProvider)),
);
