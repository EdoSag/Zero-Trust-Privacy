import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/tools/dns_check.dart';
import 'package:zerotrust_privacy/tools/photo.dart';
import 'package:zerotrust_privacy/tools/tools_source.dart';
import 'package:zerotrust_privacy/ui/dns_guide_page.dart';
import 'package:zerotrust_privacy/ui/link_cleaner_page.dart';
import 'package:zerotrust_privacy/ui/photo_check_page.dart';
import 'package:zerotrust_privacy/ui/privacy_home.dart';
import 'package:zerotrust_privacy/ui/tools_page.dart';

import 'support/app.dart';
import 'support/fake_tools.dart';

double top(WidgetTester tester, String key) => tester.getRect(byKey(key)).top;

void main() {
  late World world;
  setUp(() => world = World());

  group('tools', () {
    testWidgets('the door sits between Check an APK and the checklist', (
      tester,
    ) async {
      await show(tester, const PrivacyHome(), world);
      expect(top(tester, 'home-tools'), greaterThan(top(tester, 'home-apk')));
      expect(
        tester.getRect(byKey('home-tools')).bottom,
        lessThan(top(tester, 'home-checklist') + 1),
      );
      await tester.tap(byKey('home-tools'));
      await tester.pumpAndSettle();
      expect(find.text('Tools'), findsWidgets);
      for (final key in ['tools-photo', 'tools-link', 'tools-dns']) {
        expect(byKey(key), findsOneWidget);
      }
    });

    testWidgets('names the tracker-blocking DNS in use', (tester) async {
      setFact(world.probe, 'global.private_dns_mode', 'hostname');
      setFact(world.probe, 'network.privateDnsServer', 'dns.adguard-dns.com');
      await show(tester, const ToolsPage(), world);
      expect(find.text('In use: AdGuard DNS'), findsOneWidget);
    });
  });

  group('photo check', () {
    testWidgets('shows where, when and with what, grouped and in order', (
      tester,
    ) async {
      await show(tester, const PrivacyHome(), world);
      await tester.tap(byKey('home-tools'));
      await tester.pumpAndSettle();
      await tester.tap(byKey('tools-photo'));
      await tester.pumpAndSettle();

      expect(world.tools.picks, 1);
      expect(find.byType(PhotoCheckPage), findsOneWidget);
      expect(
        find.text('This photo tells where it was taken, and 9 details in all'),
        findsOneWidget,
      );
      expect(find.text('31.77665, 35.23441'), findsOneWidget);
      expect(find.text('742 m'), findsOneWidget);
      expect(find.text('Pixel 10 Pro'), findsOneWidget);
      expect(
        find.textContaining('the video of a motion photo'),
        findsOneWidget,
      );
      // Where first, then when, then with what, then the hidden parts.
      final order = [
        'photo-detail-location',
        'photo-detail-taken',
        'photo-detail-model',
        'photo-detail-makerNote',
        'photo-detail-appended',
        'photo-clean',
        'photo-phone-only',
      ];
      for (var i = 1; i < order.length; i++) {
        expect(
          top(tester, order[i]),
          greaterThan(top(tester, order[i - 1])),
          reason: order[i],
        );
      }
      expectButtonsFit(tester, pixel.width);
    });

    testWidgets('makes a clean copy, reads it again, shares and saves it', (
      tester,
    ) async {
      await show(tester, const PhotoCheckPage(copy: photoCopy), world);
      await tester.tap(byKey('photo-clean'));
      await tester.pumpAndSettle();

      expect(world.tools.cleaned, [photoCopy.path]);
      expect(
        find.text(
          'PXL_20261206-clean.jpg is ready, and none of these details are in '
          'it: the copy was read again to make sure.',
        ),
        findsOneWidget,
      );
      expect(byKey('photo-clean'), findsNothing);
      expect(byKey('photo-redrawn'), findsNothing);

      await tester.tap(byKey('photo-share'));
      await tester.pumpAndSettle();
      expect(world.tools.sharedOut, ['/cache/photo-check/2.jpg']);

      await tester.tap(byKey('photo-save'));
      await tester.pumpAndSettle();
      expect(world.tools.saved, ['PXL_20261206-clean.jpg']);
      expect(find.text('Saved.'), findsOneWidget);
      expectButtonsFit(tester, pixel.width, atLeast: 2);
    });

    testWidgets('says what a copy still holds, and when it was redrawn', (
      tester,
    ) async {
      world.tools.clean = const CleanPhoto(
        path: '/cache/photo-check/3.jpg',
        name: 'IMG-clean.jpg',
        mime: 'image/jpeg',
        redrawn: true,
      );
      world.tools.readings['/cache/photo-check/3.jpg'] = PhotoReading.fromMap(
        const {
          'ok': true,
          'details': {'model': 'Pixel 10 Pro'},
        },
      );
      await show(tester, const PhotoCheckPage(copy: photoCopy), world);
      await tester.tap(byKey('photo-clean'));
      await tester.pumpAndSettle();
      expect(
        find.text('The copy still has: Phone or camera. Share it with care.'),
        findsOneWidget,
      );
      expect(byKey('photo-redrawn'), findsOneWidget);
    });

    testWidgets('says when a turned photo was drawn the right way up', (
      tester,
    ) async {
      world.tools.clean = const CleanPhoto(
        path: '/cache/photo-check/4.png',
        name: 'scan-clean.png',
        mime: 'image/png',
        turned: true,
      );
      await show(tester, const PhotoCheckPage(copy: photoCopy), world);
      await tester.tap(byKey('photo-clean'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'This photo was stored turned on its side, so the copy is the '
          'picture drawn again the right way up as a PNG.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('a photo with nothing in it says so', (tester) async {
      world.tools.readings[photoCopy.path!] = PhotoReading.fromMap(const {
        'ok': true,
        'details': {'latitude': 0.0, 'longitude': 0.0},
      });
      await show(tester, const PhotoCheckPage(copy: photoCopy), world);
      // 0,0 is a camera with no fix, not a place.
      expect(
        find.text(
          'This photo carries no details about where, when or with what it '
          'was taken.',
        ),
        findsOneWidget,
      );
      expect(find.text('Make a clean copy anyway'), findsOneWidget);
    });

    testWidgets('a file that is not a photo is told plainly', (tester) async {
      world.tools.readings[photoCopy.path!] = const PhotoReading(ok: false);
      await show(tester, const PhotoCheckPage(copy: photoCopy), world);
      expect(byKey('photo-unreadable'), findsOneWidget);
    });

    testWidgets('the copies are deleted when the page closes', (tester) async {
      await show(tester, const PrivacyHome(), world);
      world.tools.share(const SharedPhoto(photoCopy));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoCheckPage), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(world.tools.clears, 1);
      expect(world.tools.clearedPaths, [photoCopy.path]);
    });

    testWidgets('a copy finished after the page closed is deleted too', (
      tester,
    ) async {
      world.tools.cleanGate = Completer<void>();
      await show(tester, const PrivacyHome(), world);
      world.tools.share(const SharedPhoto(photoCopy));
      await tester.pumpAndSettle();
      await tester.tap(byKey('photo-clean'));
      await tester.pump();
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(world.tools.clearedPaths, [photoCopy.path]);
      world.tools.cleanGate!.complete();
      await tester.pumpAndSettle();
      expect(world.tools.clearedPaths, [
        photoCopy.path,
        '/cache/photo-check/2.jpg',
      ]);
    });

    testWidgets('sharing the copy keeps the app unlocked until it is back', (
      tester,
    ) async {
      var holding = 0;
      world.hold = (wait) async {
        holding++;
        await wait();
        holding--;
      };
      await show(tester, const PhotoCheckPage(copy: photoCopy), world);
      await tester.tap(byKey('photo-clean'));
      await tester.pumpAndSettle();
      await tester.tap(byKey('photo-share'));
      await tester.pump();
      // Android answered as the share sheet opened; still held.
      expect(world.tools.sharedOut, ['/cache/photo-check/2.jpg']);
      expect(holding, 1);
      await tester.pump(const Duration(seconds: 6));
      expect(holding, 0);
    });

    testWidgets('closing one photo check keeps the other one\'s files', (
      tester,
    ) async {
      const second = PhotoCopy.made(
        path: '/cache/photo-check/9',
        name: 'second.jpg',
        size: 1000,
      );
      world.tools.readings[second.path!] = pixelPhoto();
      await show(tester, const PrivacyHome(), world);
      world.tools.share(const SharedPhoto(photoCopy));
      await tester.pumpAndSettle();
      await tester.tap(byKey('photo-clean'));
      await tester.pumpAndSettle();
      world.tools.share(const SharedPhoto(second));
      await tester.pumpAndSettle();
      expect(
        find.byType(PhotoCheckPage, skipOffstage: false),
        findsNWidgets(2),
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      // Only the second page's own copy went; the first page's photo and
      // its clean copy are still there to share.
      expect(world.tools.clearedPaths, [second.path]);
      expect(byKey('photo-share'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(world.tools.clearedPaths, [
        second.path,
        photoCopy.path,
        '/cache/photo-check/2.jpg',
      ]);
    });

    testWidgets('fits a small phone in Hebrew', (tester) async {
      await show(
        tester,
        const PhotoCheckPage(copy: photoCopy),
        world,
        size: smallPhone,
        locale: hebrew,
      );
      expect(find.text('איפה'), findsOneWidget);
      await tester.tap(byKey('photo-clean'));
      await tester.pumpAndSettle();
      expectButtonsFit(tester, smallPhone.width, atLeast: 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('link cleaner', () {
    testWidgets('a text shared from another app opens cleaned', (tester) async {
      await show(tester, const PrivacyHome(), world);
      world.tools.share(
        const SharedText('Look: https://youtu.be/abc?si=Xy12&t=42 and enjoy'),
      );
      await tester.pumpAndSettle();
      expect(find.byType(LinkCleanerPage), findsOneWidget);
      expect(
        tester.widget<SelectableText>(byKey('link-cleaned')).data,
        'https://youtu.be/abc?t=42',
      );
      expect(find.text('1 part taken out:'), findsOneWidget);
      expect(find.text('si=Xy12'), findsOneWidget);
      expectButtonsFit(tester, pixel.width, atLeast: 2);
    });

    testWidgets('a shared text that waited for the unlock still opens', (
      tester,
    ) async {
      world.tools.waiting = const SharedText('https://a.example/?fbclid=1');
      await show(tester, const PrivacyHome(), world);
      expect(find.byType(LinkCleanerPage), findsOneWidget);
    });

    testWidgets('copies the clean link, says when there is nothing to do', (
      tester,
    ) async {
      final copied = <String>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied.add((call.arguments as Map)['text'] as String);
          }
          return null;
        },
      );
      await show(tester, const LinkCleanerPage(), world);
      await tester.enterText(
        byKey('link-input'),
        'https://example.com/page?id=1',
      );
      await tester.pumpAndSettle();
      expect(find.text('No tracking parts known to ZT Privacy'), findsOne);
      await tester.tap(byKey('link-copy'));
      await tester.pumpAndSettle();
      expect(copied, ['https://example.com/page?id=1']);

      await tester.enterText(byKey('link-input'), 'just words');
      await tester.pumpAndSettle();
      expect(byKey('link-none'), findsOneWidget);
      expect(byKey('link-result'), findsNothing);
    });

    testWidgets('the link reads left to right in Hebrew', (tester) async {
      await show(
        tester,
        const LinkCleanerPage(
          initialText:
              'https://www.google.com/url?q=https://news.example.com/a?utm_source=x',
        ),
        world,
        size: smallPhone,
        locale: hebrew,
      );
      expect(byKey('link-unwrapped'), findsOneWidget);
      final cleaned = byKey('link-cleaned');
      expect(
        tester.widget<SelectableText>(cleaned).data,
        'https://news.example.com/a',
      );
      // Starts at the left edge of the card, not the right.
      final card = tester.getRect(byKey('link-result'));
      expect(tester.getRect(cleaned).left, lessThan(card.left + 40));
      expectButtonsFit(tester, smallPhone.width, atLeast: 2);
    });
  });

  group('tracker-blocking DNS', () {
    testWidgets('says Private DNS is off, and the test finds no blocking', (
      tester,
    ) async {
      await show(tester, const DnsGuidePage(), world);
      expect(find.textContaining('Private DNS is off'), findsOneWidget);
      expect(byKey('dns-vpn'), findsOneWidget);
      for (final service in dnsServices) {
        expect(find.text(service.host), findsOneWidget);
      }
      await tester.tap(byKey('dns-test'));
      await tester.pumpAndSettle();
      expect(world.tools.asked.single, dnsTestHosts);
      expect(
        find.text('Nothing is blocked: every tracker server was found.'),
        findsOneWidget,
      );
      expectButtonsFit(tester, pixel.width, atLeast: 2);
    });

    testWidgets('names the service in use and finds the blocking', (
      tester,
    ) async {
      setFact(world.probe, 'global.private_dns_mode', 'hostname');
      setFact(world.probe, 'network.privateDnsServer', 'noads.joindns4.eu');
      world.tools.blockTrackers(answer: 'zero');
      await show(tester, const DnsGuidePage(), world);
      expect(
        find.text('Private DNS uses DNS4EU, which blocks trackers.'),
        findsOneWidget,
      );
      await tester.tap(byKey('dns-test'));
      await tester.pumpAndSettle();
      expect(
        find.text('Blocking works: 5 of 5 tracker servers were refused.'),
        findsOneWidget,
      );
      expect(find.text('Refused'), findsNWidgets(5));
    });

    testWidgets('no DNS at all is not taken for blocking', (tester) async {
      world.tools.blockTrackers();
      world.tools.dns[dnsControlHost] = const DnsAnswer(
        host: dnsControlHost,
        error: 'noAnswer',
      );
      await show(tester, const DnsGuidePage(), world);
      await tester.tap(byKey('dns-test'));
      await tester.pumpAndSettle();
      expect(find.textContaining('could not look up anything'), findsOne);
      expect(find.text('Refused'), findsNothing);
    });

    testWidgets('fits a small phone in Hebrew', (tester) async {
      await show(
        tester,
        const DnsGuidePage(),
        world,
        size: smallPhone,
        locale: hebrew,
      );
      await tester.tap(byKey('dns-test'));
      await tester.pumpAndSettle();
      expectButtonsFit(tester, smallPhone.width, atLeast: 2);
      expect(tester.takeException(), isNull);
    });
  });

  group('DNS answers', () {
    test(
      'a refused name, 0.0.0.0 and the phone itself all count as blocked',
      () {
        expect(const DnsAnswer(host: 'a', error: 'noAnswer').blocked, isTrue);
        expect(
          const DnsAnswer(host: 'a', addresses: ['0.0.0.0', '::']).blocked,
          isTrue,
        );
        expect(
          const DnsAnswer(host: 'a', addresses: ['127.0.0.1']).blocked,
          isTrue,
        );
        expect(
          const DnsAnswer(
            host: 'a',
            addresses: ['0.0.0.0', '203.0.113.1'],
          ).blocked,
          isFalse,
        );
        expect(const DnsAnswer(host: 'a', error: 'timeout').blocked, isFalse);
      },
    );

    test('timeouts are left out of the count, not guessed', () {
      final result = DnsResult.from([
        for (final host in dnsTrackerHosts.take(2))
          DnsAnswer(host: host, error: 'noAnswer'),
        for (final host in dnsTrackerHosts.skip(2))
          DnsAnswer(host: host, error: 'timeout'),
        const DnsAnswer(host: dnsControlHost, addresses: ['203.0.113.7']),
      ]);
      expect(result.verdict, DnsVerdict.blocks);
    });
  });
}
