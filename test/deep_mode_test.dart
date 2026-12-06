import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/deep/deep_use.dart';
import 'package:zerotrust_privacy/probe/device_probe.dart';
import 'package:zerotrust_privacy/ui/app_page.dart';
import 'package:zerotrust_privacy/ui/deep_mode_page.dart';
import 'package:zerotrust_privacy/ui/privacy_home.dart';

import 'support/app.dart';

final now = DateTime.now();
int ago(Duration d) => now.subtract(d).millisecondsSinceEpoch;

OpUse op(
  String package,
  String op, {
  int used = 0,
  int refused = 0,
  bool running = false,
}) => OpUse(
  package: package,
  op: op,
  lastAccess: used,
  lastReject: refused,
  running: running,
);

DeepModeReport working() => DeepModeReport(
  permissionGranted: true,
  attempts: const [DeepModeAttempt(step: 'plain', ok: true)],
  entries: [
    op(
      'com.maps',
      'android:fine_location',
      used: ago(const Duration(hours: 2)),
    ),
    op(
      'com.maps',
      'android:coarse_location',
      used: ago(const Duration(hours: 1)),
    ),
    op('com.camera', 'android:camera', used: ago(const Duration(days: 3))),
    op('com.notes', 'android:record_audio', running: true),
    op('com.notes', 'android:camera', refused: ago(const Duration(days: 1))),
    op('com.old', 'android:record_audio', used: ago(const Duration(days: 30))),
    // Never used: left out.
    op('com.camera', 'android:read_contacts'),
    // This app itself: left out.
    op(
      DeepModeReport.ownPackage,
      'android:camera',
      used: ago(const Duration(minutes: 1)),
    ),
  ],
);

void main() {
  group('the record', () {
    test('one row per app and kind, newest first, in use now on top', () {
      final deep = DeepUse.from(working());
      expect(deep.works, isTrue);
      final location = deep.of(UseKind.location);
      expect(location, hasLength(1));
      expect(
        location.single.lastUsed!.millisecondsSinceEpoch,
        ago(const Duration(hours: 1)),
      );
      expect(deep.of(UseKind.microphone).map((u) => u.package), [
        'com.notes',
        'com.old',
      ]);
      expect(deep.of(UseKind.contacts), isEmpty);
      expect(
        deep.uses.where((u) => u.package == DeepModeReport.ownPackage),
        isEmpty,
      );
      // Maps, camera and notes in the last week; the old one is not.
      expect(deep.appsSince(now.subtract(const Duration(days: 7))), 3);
    });

    test('without the grant, Android\'s refusal is kept', () {
      final deep = DeepUse.from(
        const DeepModeReport(
          permissionGranted: false,
          attempts: [
            DeepModeAttempt(step: 'plain', ok: false, error: 'Security: no'),
          ],
        ),
      );
      expect(deep.works, isFalse);
      expect(deep.granted, isFalse);
      expect(deep.problem, 'Security: no');
    });
  });

  group('screens', () {
    late World world;
    setUp(() => world = World());

    testWidgets('before the step: why, the steps in order, and the command', (
      tester,
    ) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      await show(tester, const DeepModePage(), world);
      expect(byKey('deep-granted-no-record'), findsNothing);
      final order = [
        'deep-why',
        'deep-step-1',
        'deep-step-2',
        'deep-step-3',
        'deep-command',
        'deep-step-4',
        'deep-check',
        'deep-open-privacy',
      ];
      var top = 0.0;
      for (final key in order) {
        final rect = tester.getRect(byKey(key));
        expect(rect.top, greaterThanOrEqualTo(top), reason: key);
        top = rect.top;
      }
      expect(find.text(deepModeCommand), findsOneWidget);
      await tester.tap(byKey('deep-copy'));
      await tester.pumpAndSettle();
      expect(copied, deepModeCommand);
      expect(find.text('Copied.'), findsOneWidget);
      await tester.tap(byKey('deep-open-privacy'));
      await tester.pumpAndSettle();
      expect(world.probe.opened, ['privacy']);
    });

    testWidgets('granted with no record says so, Check again reads again', (
      tester,
    ) async {
      world.probe.deepReport = const DeepModeReport(
        permissionGranted: true,
        attempts: [DeepModeAttempt(step: 'plain', ok: true)],
      );
      await show(tester, const DeepModePage(), world);
      expect(byKey('deep-granted-no-record'), findsOneWidget);
      world.probe.deepReport = working();
      await tester.tap(byKey('deep-check'));
      await tester.pumpAndSettle();
      expect(byKey('deep-kind-camera'), findsOneWidget);
    });

    testWidgets('with the record: by kind, newest first, opens the app', (
      tester,
    ) async {
      world.probe.deepReport = working();
      await show(tester, const DeepModePage(), world);
      expect(byKey('deep-none-contacts'), findsOneWidget);
      expect(
        tester.getRect(byKey('deep-microphone-com.notes')).top,
        lessThan(tester.getRect(byKey('deep-microphone-com.old')).top),
      );
      expect(
        find.descendant(
          of: byKey('deep-microphone-com.notes'),
          matching: find.text('In use now'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: byKey('deep-camera-com.notes'),
          matching: find.textContaining('Android refused it'),
        ),
        findsOneWidget,
      );
      final kinds = ['camera', 'microphone', 'location', 'contacts'];
      for (var i = 1; i < kinds.length; i++) {
        expect(
          tester.getRect(byKey('deep-kind-${kinds[i]}')).top,
          greaterThan(tester.getRect(byKey('deep-kind-${kinds[i - 1]}')).top),
        );
      }
      await tester.tap(byKey('deep-location-com.maps'));
      await tester.pumpAndSettle();
      expect(find.byType(AppPage), findsOneWidget);
      expect(byKey('app-deep'), findsOneWidget);
      expect(byKey('app-deep-location'), findsOneWidget);
    });

    testWidgets('the dashboard door says how many apps used them this week', (
      tester,
    ) async {
      await show(tester, const PrivacyHome(), world);
      expect(
        find.descendant(
          of: byKey('home-deep'),
          matching: find.textContaining('one-time step on a computer'),
        ),
        findsOneWidget,
      );
      world.probe.deepReport = working();
      await tester.tap(byKey('home-refresh'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: byKey('home-deep'),
          matching: find.text('3 apps used them in the last 7 days'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('fits a small phone in Hebrew', (tester) async {
      await show(
        tester,
        const DeepModePage(),
        world,
        size: const Size(320, 640),
        locale: const Locale('he'),
      );
      expect(tester.takeException(), isNull);
      world.probe.deepReport = working();
      await show(
        tester,
        const DeepModePage(),
        world,
        size: const Size(320, 640),
        locale: const Locale('he'),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
