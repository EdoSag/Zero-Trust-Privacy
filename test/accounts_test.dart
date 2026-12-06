import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/accounts/account_list.dart';
import 'package:zerotrust_privacy/accounts/letter.dart';
import 'package:zerotrust_privacy/breaches/watched_service.dart';
import 'package:zerotrust_privacy/ui/accounts_page.dart';
import 'package:zerotrust_privacy/ui/tools_page.dart';

import 'support/app.dart';

final today = DateTime(2026, 12, 6);

void main() {
  group('the list inside the app', () {
    final list = AccountList.parse(
      File('assets/accounts/accounts.json').readAsStringSync(),
    );

    test('is JustDeleteMe\'s, every page a web page', () {
      expect(list.sites.length, greaterThan(2000));
      for (final site in list.sites) {
        final page = site.page;
        if (page != null) {
          expect(['https', 'http'], contains(page.scheme), reason: site.name);
        }
      }
      expect(
        File('assets/accounts/NOTICE.md').readAsStringSync(),
        contains('MIT License'),
      );
    });

    test('matches a Breach watch service by its site, and searches', () {
      expect(list.forDomain('facebook.com')?.name, contains('Facebook'));
      expect(list.forDomain('www.facebook.com'), isNotNull);
      expect(list.forDomain('nowhere.invalid'), isNull);
      final found = list.search('face');
      expect(found.first.name.toLowerCase(), startsWith('face'));
      expect(list.search('  '), isEmpty);
    });
  });

  group('letters', () {
    test('GDPR copy in English names the article and the month', () {
      final letter = writeLetter(
        const LetterInput(
          service: 'Example Shop',
          name: 'Dana Cohen',
          account: 'dana@example.com',
        ),
        today,
      );
      expect(letter.subject, contains('Article 15'));
      expect(letter.body, contains('Example Shop holds about me'));
      expect(letter.body, contains('Article 12(3)'));
      expect(letter.body, contains('My account: dana@example.com'));
      expect(letter.body, endsWith('Dana Cohen\n06.12.2026'));
    });

    test('Israeli deletion in Hebrew names section 17F, no month', () {
      final letter = writeLetter(
        const LetterInput(
          service: 'Example Shop',
          kind: LetterKind.delete,
          law: LetterLaw.israel,
          hebrew: true,
        ),
        today,
      );
      expect(letter.body, contains('סעיף 17ו'));
      expect(letter.body, contains('[שם מלא]'));
      expect(letter.body, isNot(contains('12(3)')));
    });

    test('every kind, law and language has a subject and a body', () {
      for (final kind in LetterKind.values) {
        for (final law in LetterLaw.values) {
          for (final hebrew in [false, true]) {
            final letter = writeLetter(
              LetterInput(service: 'S', kind: kind, law: law, hebrew: hebrew),
              today,
            );
            expect(letter.subject, isNotEmpty);
            expect(letter.body, contains('S'));
          }
        }
      }
    });
  });

  group('screens', () {
    late World world;
    setUp(() => world = World());

    testWidgets('the tools door, then Breach watch services first', (
      tester,
    ) async {
      world.watch.put(const [
        WatchedService(
          id: 'watch-1',
          domain: 'shop.example',
          name: 'Example Shop',
        ),
        WatchedService(
          id: 'watch-2',
          domain: 'unknown.example',
          name: 'Unknown',
        ),
      ]);
      await show(tester, const ToolsPage(), world);
      expect(
        tester.getRect(byKey('tools-accounts')).top,
        greaterThan(tester.getRect(byKey('tools-alternatives')).top),
      );
      await tester.tap(byKey('tools-accounts'));
      await tester.pumpAndSettle();
      expect(byKey('close-watched-shop.example'), findsOneWidget);
      expect(
        find.descendant(
          of: byKey('close-watched-unknown.example'),
          matching: find.text('Not in the list'),
        ),
        findsOneWidget,
      );
      expect(
        find.text('Account list: JustDeleteMe, MIT licence.'),
        findsOneWidget,
      );
      await tester.tap(byKey('close-watched-shop.example'));
      await tester.pumpAndSettle();
      expect(byKey('close-notes'), findsOneWidget);
      // No page in the list for it: only the letter.
      expect(byKey('close-open-page'), findsNothing);
      await tester.tap(byKey('close-letter'));
      await tester.pumpAndSettle();
      expect(byKey('letter-email'), findsOneWidget);
    });

    testWidgets('search, and a letter to a service not in the list', (
      tester,
    ) async {
      await show(tester, const AccountsPage(), world);
      expect(byKey('close-watched-none'), findsOneWidget);
      await tester.enterText(byKey('close-search'), 'examplebook');
      await tester.pumpAndSettle();
      expect(byKey('close-result-Examplebook'), findsOneWidget);
      await tester.enterText(byKey('close-search'), 'Corner Bakery');
      await tester.pumpAndSettle();
      expect(byKey('close-no-results'), findsOneWidget);
      await tester.tap(byKey('close-write-any'));
      await tester.pumpAndSettle();
      expect(find.text('Letter to Corner Bakery'), findsOneWidget);
      expect(byKey('letter-email'), findsNothing);
    });

    testWidgets('the letter follows the choices; copy, share and email', (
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
      await show(
        tester,
        LetterPage(
          service: 'Example Shop',
          email: 'privacy@shop.example',
          today: today,
        ),
        world,
      );
      final order = [
        'letter-kind',
        'letter-law',
        'letter-language',
        'letter-name',
        'letter-account',
        'letter-preview',
        'letter-email',
        'letter-share',
        'letter-copy',
      ];
      var top = 0.0;
      for (final key in order) {
        final rect = tester.getRect(byKey(key));
        expect(rect.top, greaterThanOrEqualTo(top), reason: key);
        top = rect.top;
      }
      expect(find.textContaining('Article 15'), findsOneWidget);
      await tester.tap(byKey('letter-kind-LetterKind.delete'));
      await tester.enterText(byKey('letter-name'), 'Dana Cohen');
      await tester.pumpAndSettle();
      expect(find.textContaining('Article 17'), findsOneWidget);
      await tester.tap(byKey('letter-copy'));
      await tester.pumpAndSettle();
      expect(copied, contains('Dana Cohen'));
      await tester.tap(byKey('letter-share'));
      await tester.pumpAndSettle();
      expect(world.probe.shared, hasLength(1));
      await tester.tap(byKey('letter-email'));
      await tester.pumpAndSettle();
      expect(world.links.single.scheme, 'mailto');
      expect(world.links.single.path, 'privacy@shop.example');
      expect(
        Uri.decodeComponent(world.links.single.toString()),
        contains('Article 17'),
      );
      await tester.tap(byKey('letter-language-true'));
      await tester.pumpAndSettle();
      expect(find.textContaining('סעיף 17'), findsOneWidget);
    });

    testWidgets('fits a small phone in Hebrew, letter in Hebrew', (
      tester,
    ) async {
      await show(
        tester,
        LetterPage(service: 'Example Shop', today: today),
        world,
        size: const Size(320, 640),
        locale: const Locale('he'),
      );
      expect(tester.takeException(), isNull);
      expect(find.textContaining('ברצוני'), findsOneWidget);
    });
  });
}
