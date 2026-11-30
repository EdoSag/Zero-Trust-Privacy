import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/breaches/breach_source.dart';
import 'package:zerotrust_privacy/breaches/watched_service.dart';
import 'package:zerotrust_privacy/l10n/generated/app_l10n_en.dart';
import 'package:zerotrust_privacy/l10n/generated/app_l10n_he.dart';
import 'package:zerotrust_privacy/ui/breach_page.dart';
import 'package:zerotrust_privacy/ui/breach_watch_page.dart';
import 'package:zerotrust_privacy/ui/password_check_page.dart';
import 'package:zerotrust_privacy/ui/privacy_home.dart';
import 'package:zerotrust_privacy/ui/service_picker_page.dart';
import 'package:zerotrust_privacy/ui/widgets.dart';

import 'support/app.dart';
import 'support/fake_breaches.dart';

final en = AppL10nEn();
final he = AppL10nHe();

const adobeService = WatchedService(
  id: 'watch-adobe',
  domain: 'adobe.com',
  name: 'Adobe',
);
const linkedInService = WatchedService(
  id: 'watch-linkedin',
  domain: 'linkedin.com',
  name: 'LinkedIn',
  handled: {'LinkedIn'},
);
const shopService = WatchedService(
  id: 'watch-shop',
  domain: 'cornershop.example',
  name: 'Corner Shop',
);
const quietService = WatchedService(
  id: 'watch-quiet',
  domain: 'quiet.example',
  name: 'Quiet',
);

/// A phone that has the list and watches four services: three breaches
/// are left to deal with (Corner Shop, LinkedIn's second one, Adobe).
World watchingWorld() => World()
  ..keepBreachList()
  ..watch.put(const [adobeService, linkedInService, shopService, quietService]);

String textOf(WidgetTester tester, String key) {
  final widget = tester.widget(byKey(key));
  return widget is Paragraph ? widget.text : (widget as Text).data!;
}

/// The words of the row [key]: its title and what is under it.
List<String> rowTexts(WidgetTester tester, String key) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: byKey(key), matching: find.byType(Text)),
  ))
    text.data ?? '',
];

double top(WidgetTester tester, Finder finder) => tester.getRect(finder).top;

void main() {
  group('the door on the dashboard', () {
    String door(WidgetTester tester) => rowTexts(tester, 'home-breaches').last;

    testWidgets('before the list was downloaded nothing is asked', (
      tester,
    ) async {
      final world = World();
      await show(tester, const PrivacyHome(), world);
      expect(rowTexts(tester, 'home-breaches').first, 'Breach watch');
      expect(door(tester), en.breachTileStart);
      expect(world.breaches.allAsked + world.breaches.latestAsked, 0);
      // Between "What changed" and the device checklist.
      expect(
        top(tester, byKey('home-breaches')),
        greaterThan(tester.getRect(byKey('home-changes')).bottom - 1),
      );
      expect(
        tester.getRect(byKey('home-breaches')).bottom,
        lessThan(top(tester, byKey('home-checklist')) + 1),
      );
    });

    testWidgets('with the list and no services it asks to pick some', (
      tester,
    ) async {
      final world = World()..keepBreachList();
      await show(tester, const PrivacyHome(), world);
      expect(door(tester), en.breachTileNoServices);
    });

    testWidgets('counts what is left to deal with, on the icon too', (
      tester,
    ) async {
      await show(tester, const PrivacyHome(), watchingWorld());
      expect(door(tester), '3 breaches to deal with');
      expect(
        find.descendant(
          of: byKey('home-breaches'),
          matching: find.widgetWithText(Badge, '3'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('says so when everything was dealt with', (tester) async {
      final world = World()
        ..keepBreachList()
        ..watch.put([
          adobeService.withHandled({'Adobe'}),
          quietService,
        ]);
      await show(tester, const PrivacyHome(), world);
      expect(door(tester), 'Nothing to deal with in 2 services');
      expect(
        find.descendant(
          of: byKey('home-breaches'),
          matching: find.byType(Badge),
        ),
        findsNothing,
      );
    });

    testWidgets('a day-old list is brought up to date when the app opens', (
      tester,
    ) async {
      final world = World()..keepBreachList(age: const Duration(hours: 30));
      world.breaches.list = [
        ...someBreaches(),
        breachJson(
          'Quiet',
          domain: 'quiet.example',
          added: '2026-11-28T08:00:00Z',
        ),
      ];
      world.watch.put(const [quietService]);
      await show(tester, const PrivacyHome(), world);
      expect(world.breaches.latestAsked, 1);
      expect(world.breaches.allAsked, 1);
      expect(door(tester), '1 breach to deal with');
    });
  });

  group('Breach watch before the first download', () {
    testWidgets('says what will be fetched and waits for the button', (
      tester,
    ) async {
      final world = World();
      await show(tester, const BreachWatchPage(), world);
      expect(textOf(tester, 'breach-intro'), en.breachIntro);
      expect(textOf(tester, 'breach-explain'), en.breachStartExplain);
      expect(find.text('Download the list'), findsOneWidget);
      expect(byKey('breach-refresh'), findsNothing);
      expect(byKey('breach-add'), findsNothing);
      expect(world.breaches.allAsked, 0);
      // The explanation comes before the button, the rest after it.
      expect(
        top(tester, byKey('breach-explain')),
        lessThan(top(tester, byKey('breach-download'))),
      );
      expect(
        top(tester, byKey('breach-download')),
        lessThan(top(tester, byKey('breach-password'))),
      );
      expectButtonsFit(tester, pixel.width);

      await tester.tap(byKey('breach-download'));
      await tester.pumpAndSettle();
      expect(world.breaches.allAsked, 1);
      expect(world.breaches.latestAsked, 0);
      expect(byKey('breach-download'), findsNothing);
      expect(textOf(tester, 'breach-no-services'), en.breachNoServices);
      expect(
        textOf(tester, 'breach-credit'),
        'Breach data: Have I Been Pwned, under the Creative Commons '
        'Attribution 4.0 licence. 6 breaches, list of 2026-11-28.',
      );
      expect(world.breachStore.kept, isNotNull);
    });

    testWidgets('shows that it is waiting for the answer', (tester) async {
      final world = World();
      world.breaches.hold = Completer<void>();
      await show(tester, const BreachWatchPage(), world);
      await tester.tap(byKey('breach-download'));
      await tester.pump();
      expect(byKey('breach-busy'), findsOneWidget);
      expect(byKey('breach-download'), findsNothing);
      world.breaches.hold!.complete();
      await tester.pumpAndSettle();
      expect(byKey('breach-busy'), findsNothing);
      expect(byKey('breach-add'), findsOneWidget);
    });

    testWidgets('a download that fails says why and can be tried again', (
      tester,
    ) async {
      final world = World();
      world.breaches.failure = const BreachSourceFailure('answer 503');
      await show(tester, const BreachWatchPage(), world);
      await tester.tap(byKey('breach-download'));
      await tester.pumpAndSettle();
      expect(
        textOf(tester, 'breach-problem'),
        'The list could not be downloaded (answer 503). '
        'Check the connection and try again.',
      );
      expect(
        top(tester, byKey('breach-problem')),
        lessThan(top(tester, byKey('breach-download'))),
      );
      world.breaches.failure = null;
      await tester.tap(byKey('breach-download'));
      await tester.pumpAndSettle();
      expect(byKey('breach-problem'), findsNothing);
      expect(byKey('breach-add'), findsOneWidget);
    });
  });

  group('Breach watch with services', () {
    testWidgets('lists what to deal with, then the services, in order', (
      tester,
    ) async {
      final world = watchingWorld();
      await show(tester, const BreachWatchPage(), world);
      // Nothing was asked: the list is fresh.
      expect(world.breaches.allAsked + world.breaches.latestAsked, 0);

      // The breach added last comes first.
      expect(rowTexts(tester, 'breach-open-0'), [
        'Corner Shop',
        'Leaked: Credit cards, Email addresses, Physical addresses',
      ]);
      expect(
        rowTexts(tester, 'breach-open-1').first,
        'LinkedIn Scraped Data (2021)',
      );
      expect(rowTexts(tester, 'breach-open-2').first, 'Adobe');
      expect(byKey('breach-open-3'), findsNothing);

      // The services by name, each with where it stands.
      expect(rowTexts(tester, 'breach-service-0').sublist(1), [
        'Adobe',
        '1 breach to deal with',
      ]);
      expect(rowTexts(tester, 'breach-service-1').sublist(1), [
        'Corner Shop',
        '1 breach to deal with',
      ]);
      expect(rowTexts(tester, 'breach-service-2').sublist(1), [
        'LinkedIn',
        '1 breach to deal with',
      ]);
      expect(rowTexts(tester, 'breach-service-3').sublist(1), [
        'Quiet',
        'No known breach',
      ]);

      final order = [
        'breach-intro',
        'breach-open-0',
        'breach-open-2',
        'breach-service-0',
        'breach-service-3',
        'breach-add',
        'breach-credit',
        'breach-password',
        'breach-source',
      ];
      for (var i = 1; i < order.length; i++) {
        expect(
          top(tester, byKey(order[i])),
          greaterThan(top(tester, byKey(order[i - 1]))),
          reason: '${order[i]} under ${order[i - 1]}',
        );
      }
      expectButtonsFit(tester, pixel.width);
      // The add button spans the page.
      expect(tester.getRect(byKey('breach-add')).width, greaterThan(300));
    });

    for (final locale in const [Locale('en'), hebrew]) {
      testWidgets('fits a small phone with large text ($locale)', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.5;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await show(
          tester,
          const BreachWatchPage(),
          watchingWorld(),
          size: smallPhone,
          locale: locale,
          height: 5000,
        );
        expect(tester.takeException(), isNull);
        for (final key in ['breach-open-0', 'breach-service-3', 'breach-add']) {
          final rect = tester.getRect(byKey(key));
          expect(rect.left, greaterThanOrEqualTo(0), reason: key);
          expect(rect.right, lessThanOrEqualTo(smallPhone.width), reason: key);
        }
        expectButtonsFit(tester, smallPhone.width);
      });
    }

    testWidgets('in Hebrew what leaked is named in Hebrew', (tester) async {
      await show(
        tester,
        const BreachWatchPage(),
        watchingWorld(),
        locale: hebrew,
      );
      expect(find.text('מעקב דליפות'), findsOneWidget);
      expect(
        rowTexts(tester, 'breach-open-0').last,
        'דלף: כרטיסי אשראי, כתובות אימייל, כתובות מגורים',
      );
      expect(rowTexts(tester, 'breach-service-3').last, he.breachServiceNone);
    });

    testWidgets('nothing open is said in words', (tester) async {
      final world = World()
        ..keepBreachList()
        ..watch.put(const [quietService]);
      await show(tester, const BreachWatchPage(), world);
      expect(textOf(tester, 'breach-nothing-open'), en.breachNothingOpen);
      expect(byKey('breach-open-0'), findsNothing);
    });

    testWidgets('looking again fetches the list and says it is up to date', (
      tester,
    ) async {
      final world = watchingWorld();
      await show(tester, const BreachWatchPage(), world);
      await tester.tap(byKey('breach-refresh'));
      await tester.pumpAndSettle();
      expect(world.breaches.allAsked, 1);
      expect(find.text('The list is up to date.'), findsOneWidget);
    });

    testWidgets('a look that fails keeps the list and says how old it is', (
      tester,
    ) async {
      final world = watchingWorld();
      await show(tester, const BreachWatchPage(), world);
      world.breaches.failure = const BreachSourceFailure('no answer in time');
      await tester.tap(byKey('breach-refresh'));
      await tester.pumpAndSettle();
      expect(
        textOf(tester, 'breach-problem'),
        'Could not look for new breaches (no answer in time). '
        'This is the list of 2026-11-28.',
      );
      expect(find.text('The list is up to date.'), findsNothing);
      expect(byKey('breach-open-2'), findsOneWidget);
    });

    testWidgets('names its source and opens it', (tester) async {
      final world = watchingWorld();
      await show(tester, const BreachWatchPage(), world);
      await tester.tap(byKey('breach-source'));
      await tester.pumpAndSettle();
      expect(world.links, [Uri.parse('https://haveibeenpwned.com/')]);
    });
  });

  group('one breach', () {
    testWidgets('says what happened, what leaked and what to do', (
      tester,
    ) async {
      final world = watchingWorld();
      await show(tester, const BreachWatchPage(), world);
      await tester.tap(byKey('breach-open-2'));
      await tester.pumpAndSettle();
      expect(find.byType(BreachPage), findsOneWidget);

      expect(textOf(tester, 'breach-title'), 'Adobe');
      expect(textOf(tester, 'breach-happened'), 'Happened: 2013-10-04');
      expect(textOf(tester, 'breach-added'), 'Known since: 2013-12-04');
      expect(textOf(tester, 'breach-accounts'), 'Accounts in it: 152,445,165');
      expect(
        textOf(tester, 'breach-leaked'),
        'Email addresses, Password hints, Passwords, Usernames',
      );
      expect(byKey('breach-unverified'), findsNothing);
      expect(byKey('breach-disclosure'), findsNothing);
      // The password first.
      final advice = [
        for (var i = 0; i < 5; i++) rowTexts(tester, 'breach-advice-$i').single,
      ];
      expect(advice, [
        en.advicePassword('Adobe'),
        en.adviceSecondStep('Adobe'),
        en.adviceQuestions,
        en.adviceEmail('Adobe'),
        en.adviceUnused('Adobe'),
      ]);
      expect(byKey('breach-advice-5'), findsNothing);
      expect(
        textOf(tester, 'breach-description'),
        startsWith('In October 2013, 153 million Adobe accounts'),
      );
      // In English the note about the description's language is left out.
      expect(find.text(en.breachEnglishOnly), findsNothing);

      // Top to bottom: facts, advice, the button, the story, the source.
      final order = [
        'breach-title',
        'breach-happened',
        'breach-leaked',
        'breach-advice-0',
        'breach-handle',
        'breach-description',
        'breach-source',
      ];
      for (var i = 1; i < order.length; i++) {
        expect(
          top(tester, byKey(order[i])),
          greaterThan(top(tester, byKey(order[i - 1]))),
          reason: '${order[i]} under ${order[i - 1]}',
        );
      }
      expectButtonsFit(tester, pixel.width, atLeast: 2);
    });

    testWidgets('"I dealt with this" takes it off the list, and back', (
      tester,
    ) async {
      final world = watchingWorld();
      await show(tester, const BreachWatchPage(), world);
      await tester.tap(byKey('breach-open-2'));
      await tester.pumpAndSettle();
      expect(find.text('I dealt with this'), findsOneWidget);
      await tester.tap(byKey('breach-handle'));
      await tester.pumpAndSettle();
      expect(world.watch.now['watch-adobe']!.handled, {'Adobe'});
      expect(find.text('Not dealt with yet'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(byKey('breach-open-2'), findsNothing);
      expect(
        rowTexts(tester, 'breach-service-0').last,
        '1 known breach, dealt with',
      );

      // From the service's own page it can be opened again.
      await tester.tap(byKey('breach-service-0'));
      await tester.pumpAndSettle();
      expect(rowTexts(tester, 'service-breach-0'), [
        'Adobe',
        'Dealt with · 2013-10-04',
      ]);
      await tester.tap(byKey('service-breach-0'));
      await tester.pumpAndSettle();
      await tester.tap(byKey('breach-handle'));
      await tester.pumpAndSettle();
      expect(world.watch.now['watch-adobe']!.handled, isEmpty);
      expect(find.text('I dealt with this'), findsOneWidget);
    });

    testWidgets('a mark that cannot be saved is told', (tester) async {
      final world = watchingWorld();
      await show(
        tester,
        const BreachPage(breach: 'Adobe', service: 'watch-adobe'),
        world,
      );
      world.watch.failure = StateError('offline');
      await tester.tap(byKey('breach-handle'));
      await tester.pumpAndSettle();
      expect(find.textContaining('offline'), findsOneWidget);
      expect(find.text('I dealt with this'), findsOneWidget);
    });

    testWidgets('an unconfirmed breach says so and links the notice', (
      tester,
    ) async {
      final world = watchingWorld();
      await show(
        tester,
        const BreachPage(breach: 'CornerShop', service: 'watch-shop'),
        world,
      );
      expect(textOf(tester, 'breach-unverified'), en.breachUnverified);
      // Money first for a breach with card numbers and no passwords.
      expect(rowTexts(tester, 'breach-advice-0').single, en.adviceMoney);
      expect(rowTexts(tester, 'breach-advice-1').single, en.adviceIdentity);
      await tester.tap(byKey('breach-disclosure'));
      await tester.pumpAndSettle();
      await tester.tap(byKey('breach-source'));
      await tester.pumpAndSettle();
      expect(world.links, [
        Uri.parse('https://cornershop.example/notice'),
        Uri.parse('https://haveibeenpwned.com/'),
      ]);
    });

    testWidgets('in Hebrew the story stays English, left to right', (
      tester,
    ) async {
      await show(
        tester,
        const BreachPage(breach: 'Adobe', service: 'watch-adobe'),
        watchingWorld(),
        locale: hebrew,
      );
      expect(textOf(tester, 'breach-accounts'), 'חשבונות בדליפה: 152,445,165');
      expect(
        textOf(tester, 'breach-leaked'),
        'כתובות אימייל, רמזים לסיסמה, סיסמאות, שמות משתמש',
      );
      expect(
        tester.widget<Text>(byKey('breach-description')).textDirection,
        TextDirection.ltr,
      );
      expect(find.text(he.breachEnglishOnly), findsOneWidget);
      expect(find.text(he.breachHandle), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a breach that left the list says so', (tester) async {
      await show(
        tester,
        const BreachPage(breach: 'Vanished', service: 'watch-adobe'),
        watchingWorld(),
      );
      expect(textOf(tester, 'breach-gone'), en.breachGone);
    });
  });

  group('one service', () {
    testWidgets('shows its breaches and marks them all at once', (
      tester,
    ) async {
      final world = watchingWorld();
      await show(tester, const ServicePage(service: 'watch-linkedin'), world);
      expect(textOf(tester, 'service-domain'), 'linkedin.com');
      // Their data is on the page, so their name is too.
      expect(byKey('service-source'), findsOneWidget);
      expect(rowTexts(tester, 'service-breach-0'), [
        'LinkedIn Scraped Data (2021)',
        'To deal with · 2021-04-08',
      ]);
      expect(rowTexts(tester, 'service-breach-1'), [
        'LinkedIn',
        'Dealt with · 2012-05-05',
      ]);
      expectButtonsFit(tester, pixel.width, atLeast: 2);
      expect(
        top(tester, byKey('service-handle-all')),
        greaterThan(top(tester, byKey('service-breach-1'))),
      );

      await tester.tap(byKey('service-handle-all'));
      await tester.pumpAndSettle();
      expect(world.watch.now['watch-linkedin']!.handled, {
        'LinkedIn',
        'LinkedInScrape',
      });
      expect(
        rowTexts(tester, 'service-breach-0').last,
        'Dealt with · 2021-04-08',
      );
      // Nothing left to mark.
      expect(byKey('service-handle-all'), findsNothing);
    });

    testWidgets('a service with no known breach says what happens next', (
      tester,
    ) async {
      await show(
        tester,
        const ServicePage(service: 'watch-quiet'),
        watchingWorld(),
      );
      expect(textOf(tester, 'service-none'), en.serviceNoBreaches('Quiet'));
      expect(byKey('service-handle-all'), findsNothing);
      expect(byKey('service-remove'), findsOneWidget);
      expect(byKey('service-source'), findsNothing);
    });

    testWidgets('"Stop watching" removes it and goes back', (tester) async {
      final world = watchingWorld();
      await show(tester, const BreachWatchPage(), world);
      await tester.tap(byKey('breach-service-3'));
      await tester.pumpAndSettle();
      await tester.tap(byKey('service-remove'));
      await tester.pumpAndSettle();
      expect(world.watch.now.keys, isNot(contains('watch-quiet')));
      expect(find.byType(ServicePage), findsNothing);
      expect(find.text('Quiet is no longer watched.'), findsOneWidget);
      expect(byKey('breach-service-3'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  group('adding services', () {
    testWidgets('offers the services with a known breach, by name', (
      tester,
    ) async {
      final world = World()..keepBreachList();
      await show(tester, const BreachWatchPage(), world);
      await tester.tap(byKey('breach-add'));
      await tester.pumpAndSettle();
      expect(find.byType(ServicePickerPage), findsOneWidget);
      expect(textOf(tester, 'picker-intro'), en.pickerIntro);
      expect(byKey('picker-source'), findsOneWidget);
      expect(rowTexts(tester, 'picker-adobe.com').sublist(1), [
        'Adobe',
        'adobe.com · 1 known breach',
      ]);
      expect(rowTexts(tester, 'picker-linkedin.com').sublist(1), [
        'LinkedIn',
        'linkedin.com · 2 known breaches',
      ]);
      // By name, top to bottom.
      final names = [
        'picker-adobe.com',
        'picker-bromcom.com',
        'picker-cornershop.example',
        'picker-linkedin.com',
      ];
      for (var i = 1; i < names.length; i++) {
        expect(
          top(tester, byKey(names[i])),
          greaterThan(top(tester, byKey(names[i - 1]))),
        );
      }

      await tester.tap(byKey('picker-linkedin.com'));
      await tester.pumpAndSettle();
      expect(find.text('LinkedIn added.'), findsOneWidget);
      final added = world.watch.now.values.single;
      expect(added.domain, 'linkedin.com');
      expect(added.name, 'LinkedIn');
      expect(added.addedAt, world.now.millisecondsSinceEpoch);
      // Shown as watched, and a second tap adds nothing.
      expect(rowTexts(tester, 'picker-linkedin.com').last, 'Watching');
      await tester.tap(byKey('picker-linkedin.com'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(world.watch.now, hasLength(1));

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(rowTexts(tester, 'breach-service-0').sublist(1), [
        'LinkedIn',
        '2 breaches to deal with',
      ]);
    });

    testWidgets('the search narrows by name or site', (tester) async {
      final world = World()..keepBreachList();
      await show(tester, const ServicePickerPage(), world);
      await tester.enterText(byKey('picker-search'), 'CORNER');
      await tester.pumpAndSettle();
      expect(byKey('picker-cornershop.example'), findsOneWidget);
      expect(byKey('picker-adobe.com'), findsNothing);
      expect(byKey('picker-intro'), findsNothing);

      await tester.enterText(byKey('picker-search'), 'bromcom.c');
      await tester.pumpAndSettle();
      expect(byKey('picker-bromcom.com'), findsOneWidget);
      // Not a whole site name: nothing to watch by hand.
      expect(byKey('picker-custom'), findsNothing);

      await tester.enterText(byKey('picker-search'), 'zzz');
      await tester.pumpAndSettle();
      expect(textOf(tester, 'picker-nothing'), en.pickerNothing);

      // An address pasted whole finds its service.
      await tester.enterText(byKey('picker-search'), 'https://www.Adobe.com/');
      await tester.pumpAndSettle();
      expect(byKey('picker-adobe.com'), findsOneWidget);
      expect(byKey('picker-linkedin.com'), findsNothing);
      expect(byKey('picker-custom'), findsNothing);
      expect(byKey('picker-nothing'), findsNothing);
      // A part of a listed site finds the site, and can be watched alone.
      await tester.enterText(byKey('picker-search'), 'forums.adobe.com');
      await tester.pumpAndSettle();
      expect(byKey('picker-adobe.com'), findsOneWidget);
      expect(rowTexts(tester, 'picker-custom').first, 'Watch forums.adobe.com');
    });

    testWidgets('a site that is not in the list can be watched too', (
      tester,
    ) async {
      final world = World()..keepBreachList();
      await show(tester, const ServicePickerPage(), world);
      await tester.enterText(
        byKey('picker-search'),
        'https://www.Quiet.example/',
      );
      await tester.pumpAndSettle();
      expect(rowTexts(tester, 'picker-custom'), [
        'Watch quiet.example',
        en.pickerCustomSub,
      ]);
      await tester.tap(byKey('picker-custom'));
      await tester.pumpAndSettle();
      expect(world.watch.now.values.single.domain, 'quiet.example');
      expect(world.watch.now.values.single.name, 'quiet.example');
      // Now watched: not offered a second time.
      expect(byKey('picker-custom'), findsNothing);
      expect(textOf(tester, 'picker-nothing'), 'Watching');

      // A site the list does have is offered as the service itself.
      await tester.enterText(byKey('picker-search'), 'adobe.com');
      await tester.pumpAndSettle();
      expect(byKey('picker-custom'), findsNothing);
      expect(byKey('picker-adobe.com'), findsOneWidget);
    });

    testWidgets('a service that cannot be saved is told', (tester) async {
      final world = World()..keepBreachList();
      world.watch.failure = StateError('offline');
      await show(tester, const ServicePickerPage(), world);
      await tester.tap(byKey('picker-adobe.com'));
      await tester.pumpAndSettle();
      expect(find.textContaining('offline'), findsOneWidget);
      expect(world.watch.now, isEmpty);
    });
  });

  group('the password check', () {
    TextField field(WidgetTester tester) =>
        tester.widget<TextField>(byKey('password-field'));
    FilledButton button(WidgetTester tester) =>
        tester.widget<FilledButton>(byKey('password-check'));

    testWidgets('hides what is typed and teaches the keyboard nothing', (
      tester,
    ) async {
      final world = World();
      await show(tester, const PasswordCheckPage(), world);
      expect(field(tester).obscureText, isTrue);
      expect(field(tester).autocorrect, isFalse);
      expect(field(tester).enableSuggestions, isFalse);
      expect(field(tester).enableIMEPersonalizedLearning, isFalse);
      // Nothing to check yet.
      expect(button(tester).onPressed, isNull);
      expect(textOf(tester, 'password-how'), en.passwordHow);
      expectButtonsFit(tester, pixel.width, atLeast: 2);

      await tester.tap(byKey('password-show'));
      await tester.pump();
      expect(field(tester).obscureText, isFalse);
      await tester.tap(byKey('password-show'));
      await tester.pump();
      expect(field(tester).obscureText, isTrue);
      expect(world.breaches.ranges, isEmpty);
    });

    testWidgets('a password seen in breaches is said with its number', (
      tester,
    ) async {
      final world = World();
      world.breaches.passwords['password'] = 52373976;
      await show(tester, const PasswordCheckPage(), world);
      await tester.enterText(byKey('password-field'), 'password');
      await tester.pump();
      expect(button(tester).onPressed, isNotNull);
      await tester.tap(byKey('password-check'));
      await tester.pumpAndSettle();
      expect(
        textOf(tester, 'password-result-text'),
        'This password was seen 52,373,976 times in known breaches.',
      );
      expect(find.text(en.passwordFoundAdvice), findsOneWidget);
      // Five characters of the hash left the phone.
      expect(world.breaches.ranges, ['5BAA6']);
      // Under the button, above the explanation.
      expect(
        top(tester, byKey('password-result')),
        greaterThan(top(tester, byKey('password-check'))),
      );
      expect(
        top(tester, byKey('password-how')),
        greaterThan(top(tester, byKey('password-result'))),
      );
      final card = tester.getRect(byKey('password-result'));
      expect(card.left, greaterThanOrEqualTo(8));
      expect(card.right, lessThanOrEqualTo(pixel.width - 8));

      // The answer was about that password: a changed field says nothing.
      await tester.enterText(byKey('password-field'), 'password1');
      await tester.pump();
      expect(byKey('password-result'), findsNothing);
    });

    testWidgets('seen once is said in the singular', (tester) async {
      final world = World();
      world.breaches.passwords['only-once'] = 1;
      await show(tester, const PasswordCheckPage(), world);
      await tester.enterText(byKey('password-field'), 'only-once');
      await tester.pump();
      await tester.tap(byKey('password-check'));
      await tester.pumpAndSettle();
      expect(
        textOf(tester, 'password-result-text'),
        'This password was seen once in known breaches.',
      );
    });

    testWidgets('a password in no breach is not called strong', (tester) async {
      final world = World();
      await show(tester, const PasswordCheckPage(), world);
      await tester.enterText(byKey('password-field'), 'correct horse');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(textOf(tester, 'password-result-text'), en.passwordNotFound);
      expect(find.text(en.passwordNotFoundNote), findsOneWidget);
    });

    testWidgets('a check that fails says why, in both languages', (
      tester,
    ) async {
      final world = World();
      world.breaches.failure = const BreachSourceFailure('answer 503');
      await show(tester, const PasswordCheckPage(), world, locale: hebrew);
      await tester.enterText(byKey('password-field'), 'x');
      await tester.pump();
      await tester.tap(byKey('password-check'));
      await tester.pumpAndSettle();
      expect(
        textOf(tester, 'password-result-text'),
        he.passwordFailed('answer 503'),
      );
      expect(find.text(he.passwordFoundAdvice), findsNothing);
      expect(find.text(he.passwordNotFoundNote), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('an answer for a password since changed is dropped', (
      tester,
    ) async {
      final world = World();
      world.breaches.passwords['first'] = 9;
      world.breaches.hold = Completer<void>();
      await show(tester, const PasswordCheckPage(), world);
      await tester.enterText(byKey('password-field'), 'first');
      await tester.pump();
      await tester.tap(byKey('password-check'));
      await tester.pump();
      // Busy: no second question meanwhile.
      expect(button(tester).onPressed, isNull);
      await tester.enterText(byKey('password-field'), 'second');
      await tester.pump();
      world.breaches.hold!.complete();
      await tester.pumpAndSettle();
      expect(byKey('password-result'), findsNothing);
      expect(world.breaches.ranges, hasLength(1));
    });

    testWidgets('opens from Breach watch and names its source', (tester) async {
      final world = World();
      await show(tester, const BreachWatchPage(), world);
      await tester.tap(byKey('breach-password'));
      await tester.pumpAndSettle();
      expect(find.byType(PasswordCheckPage), findsOneWidget);
      await tester.tap(byKey('password-source'));
      await tester.pumpAndSettle();
      expect(world.links, [Uri.parse('https://haveibeenpwned.com/')]);
      // The password check alone downloads no list.
      expect(world.breaches.allAsked, 0);
    });
  });
}
