import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_privacy/alternatives/alternatives.dart';
import 'package:zerotrust_privacy/ui/alternatives_page.dart';
import 'package:zerotrust_privacy/ui/app_page.dart';
import 'package:zerotrust_privacy/ui/tools_page.dart';

import 'support/app.dart';
import 'support/fake_phone.dart';

void main() {
  group('the list', () {
    test('a ZT app first, then others, without what is installed', () {
      final none = alternativesFor('com.google.android.apps.maps', {});
      expect(none.map((a) => a.name), ['Organic Maps', 'OsmAnd']);
      final chats = alternativesFor('com.whatsapp', {});
      expect(chats.first.name, 'ZT Messages');
      expect(chats.first.isZt, isTrue);
      expect(chats.first.url, ZtSuite.messages.installUrl);
      final withSignal = alternativesFor('com.whatsapp', {
        'org.thoughtcrime.securesms',
      });
      expect(withSignal.map((a) => a.name), ['ZT Messages']);
    });

    test('ZT apps that are not out yet are left out', () {
      expect(ZtSuite.mail.available, isFalse);
      final mail = alternativesFor('com.google.android.gm', {});
      expect(mail.map((a) => a.name), isNot(contains('ZT Mail')));
      expect(mail.map((a) => a.name), contains('Proton Mail'));
    });

    test('an app the list does not know has none', () {
      expect(alternativesFor('com.example.unknown', {}), isEmpty);
    });

    test(
      'every link is https, every alternative says what it is known for',
      () {
        for (final package in [
          'com.android.chrome',
          'com.google.android.apps.maps',
          'com.whatsapp',
          'com.google.android.gm',
          'com.google.android.keep',
          'com.google.android.apps.tasks',
          'com.google.android.calendar',
          'com.google.android.contacts',
          'com.truecaller',
          'com.google.android.apps.photos',
          'com.google.android.inputmethod.latin',
          'com.google.android.apps.authenticator2',
          'com.strava',
          'com.life360.android.safetymapd',
          'us.zoom.videomeetings',
          'com.google.android.apps.bard',
        ]) {
          final list = alternativesFor(package, {});
          expect(list, isNotEmpty, reason: package);
          for (final alternative in list) {
            expect(alternative.url.scheme, 'https', reason: alternative.name);
            expect(alternative.traits, isNotEmpty, reason: alternative.name);
          }
        }
      },
    );
  });

  group('screens', () {
    late World world;
    setUp(() {
      world = World();
      world.probe.installed = [
        ...world.probe.installed,
        userApp('com.whatsapp', 'WhatsApp'),
        userApp('com.android.chrome', 'Chrome', system: true),
        userApp('org.thoughtcrime.securesms', 'Signal'),
      ];
    });

    testWidgets('the tools page opens the list, by app, in order', (
      tester,
    ) async {
      await show(tester, const ToolsPage(), world);
      expect(
        tester.getRect(byKey('tools-alternatives')).top,
        greaterThan(tester.getRect(byKey('tools-dns')).top),
      );
      await tester.tap(byKey('tools-alternatives'));
      await tester.pumpAndSettle();
      expect(find.byType(AlternativesPage), findsOneWidget);
      expect(find.text('Instead of Chrome'), findsOneWidget);
      expect(find.text('Instead of WhatsApp'), findsOneWidget);
      // Signal is on the phone already: only ZT Messages for WhatsApp.
      expect(
        byKey('alt-com.whatsapp-dev.sagron.zerotrustmessages'),
        findsOneWidget,
      );
      expect(
        byKey('alt-com.whatsapp-org.thoughtcrime.securesms'),
        findsNothing,
      );
      expect(
        tester.getRect(byKey('alt-app-com.android.chrome')).top,
        lessThan(tester.getRect(byKey('alt-app-com.whatsapp')).top),
      );
      expect(find.text('Open source'), findsOneWidget);
      await tester.tap(byKey('alt-com.android.chrome-org.mozilla.firefox'));
      await tester.pumpAndSettle();
      expect(world.links, [Uri.parse('https://www.mozilla.org/firefox/')]);
    });

    testWidgets('a phone with none of them says so', (tester) async {
      world.probe.installed = somePhone();
      await show(tester, const AlternativesPage(), world);
      expect(byKey('alt-none'), findsOneWidget);
    });

    testWidgets('an app page shows its alternatives before what it holds', (
      tester,
    ) async {
      await show(tester, const AppPage(package: 'com.whatsapp'), world);
      expect(byKey('app-alternatives'), findsOneWidget);
      expect(find.text('ZT Messages'), findsOneWidget);
      expect(
        find.text('Sealed on the phone before it syncs · Open source · No ads'),
        findsOneWidget,
      );
      await show(tester, const AppPage(package: 'com.notes'), world);
      expect(byKey('app-alternatives'), findsNothing);
    });

    testWidgets('fits a small phone in Hebrew', (tester) async {
      await show(
        tester,
        const AlternativesPage(),
        world,
        size: const Size(320, 640),
        locale: const Locale('he'),
      );
      expect(find.text('במקום WhatsApp'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
