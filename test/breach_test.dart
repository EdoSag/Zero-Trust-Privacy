import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/breaches/breach.dart';
import 'package:zerotrust_privacy/breaches/breach_providers.dart';

import 'support/fake_breaches.dart';

void main() {
  group('reading the list', () {
    test('an entry as Have I Been Pwned serves it', () {
      final breach = Breach.fromJson(adobe)!;
      expect(breach.name, 'Adobe');
      expect(breach.title, 'Adobe');
      expect(breach.domain, 'adobe.com');
      expect(breach.breachDate, DateTime(2013, 10, 4));
      expect(breach.addedAt, DateTime.utc(2013, 12, 4));
      expect(breach.accounts, 152445165);
      expect(breach.dataClasses, [
        'Email addresses',
        'Password hints',
        'Passwords',
        'Usernames',
      ]);
      expect(breach.verified, isTrue);
      expect(breach.fabricated, isFalse);
      expect(breach.disclosureUrl, isNull);
      // The links are gone and the marks are characters again.
      expect(
        breach.description,
        'In October 2013, 153 million Adobe accounts were breached. '
        'The password hints were "in plain text" & easy to read.',
      );
    });

    test('the date without seconds that the documentation shows', () {
      final breach = Breach.fromJson({
        ...adobe,
        'AddedDate': '2013-12-04T00:00Z',
      })!;
      expect(breach.addedAt, DateTime.utc(2013, 12, 4));
    });

    test('an entry with parts missing is still read', () {
      final breach = Breach.fromJson({'Name': 'Bare'})!;
      expect(breach.title, 'Bare');
      expect(breach.domain, '');
      expect(breach.breachDate, isNull);
      expect(breach.addedAt, isNull);
      expect(breach.accounts, 0);
      expect(breach.description, '');
      expect(breach.dataClasses, isEmpty);
      expect(breach.verified, isTrue);
    });

    test('parts of the wrong kind are left out, never a crash', () {
      final breach = Breach.fromJson({
        'Name': 'Odd',
        'Title': 7,
        'Domain': ['x'],
        'BreachDate': 'last week',
        'AddedDate': 12,
        'PwnCount': 'many',
        'Description': null,
        'DataClasses': ['Passwords', 3, null],
        'IsVerified': false,
        'IsFabricated': true,
        'DisclosureUrl': 'javascript:alert(1)',
      })!;
      expect(breach.title, 'Odd');
      expect(breach.domain, '');
      expect(breach.breachDate, isNull);
      expect(breach.accounts, 0);
      expect(breach.dataClasses, ['Passwords']);
      expect(breach.verified, isFalse);
      expect(breach.fabricated, isTrue);
      // Only a web page is ever opened.
      expect(breach.disclosureUrl, isNull);
    });

    test('an entry without a name is skipped, the rest is kept', () {
      final breaches = parseBreaches(
        jsonEncode([
          adobe,
          {'Title': 'Nameless'},
          'not an entry',
          linkedIn,
        ]),
      );
      expect(breaches.map((b) => b.name), ['Adobe', 'LinkedIn']);
    });

    test('a text that is not a list is refused', () {
      expect(
        () => parseBreaches('{"message":"blocked"}'),
        throwsFormatException,
      );
      expect(() => parseBreaches('<html>'), throwsFormatException);
      expect(parseBreach('<html>'), isNull);
      expect(parseBreach(jsonEncode(bromcom))!.name, 'Bromcom');
    });

    test('the service notice is kept when it is a web page', () {
      expect(
        Breach.fromJson(shop)!.disclosureUrl,
        Uri.parse('https://cornershop.example/notice'),
      );
    });

    test('the real list is read on another thread', () async {
      // Some 1,000 entries with long descriptions, like the real one.
      final body = jsonEncode([
        for (var i = 0; i < 1000; i++)
          breachJson(
            'Service$i',
            domain: 'service$i.example',
            description: 'In January 2020, <a href="#">it</a> happened. ' * 20,
          ),
      ]);
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final breaches = await container.read(breachParserProvider)(body);
      expect(breaches, hasLength(1000));
      expect(breaches.last.domain, 'service999.example');
    });
  });

  group('a site\'s name', () {
    test('is written the way the list writes it', () {
      expect(normalDomain('Example.com'), 'example.com');
      expect(
        normalDomain('  https://www.Example.com/login?x=1 '),
        'example.com',
      );
      expect(
        normalDomain('http://shop.example.co.uk:8080/'),
        'shop.example.co.uk',
      );
      expect(normalDomain('example.com.'), 'example.com');
      expect(normalDomain('my-site.example'), 'my-site.example');
    });

    test('is refused when it is not one', () {
      for (final text in [
        '',
        'adobe',
        'my shop.com',
        'exa_mple.com',
        '-bad.com',
        'bad-.com',
        'a..b',
        '.com',
        'user@example.com',
        'a.b',
        '1.2.3.4',
        'example.7z9-',
      ]) {
        expect(normalDomain(text), isNull, reason: text);
      }
    });

    test('matches the same service and its parts, nothing else', () {
      expect(sameService('adobe.com', 'adobe.com'), isTrue);
      expect(sameService('adobe.com', 'forums.adobe.com'), isTrue);
      expect(sameService('forums.adobe.com', 'adobe.com'), isTrue);
      expect(sameService('adobe.com', 'notadobe.com'), isFalse);
      expect(sameService('adobe.com', 'adobe.com.evil.example'), isFalse);
      expect(sameService('adobe.com', ''), isFalse);
      expect(sameService('', ''), isFalse);
    });
  });

  group('the words of a description', () {
    test('lose their tags and get their characters back', () {
      expect(plainText('a <em>b</em>  c'), 'a b c');
      expect(
        plainText('5 &lt; 6 &gt; 4 &amp;&amp; &#39;x&#39; &#x41;'),
        "5 < 6 > 4 && 'x' A",
      );
      expect(
        plainText('caf&eacute; &unknown; &#0; &#99999999;'),
        'caf&eacute; &unknown; &#0; &#99999999;',
      );
      expect(plainText('line one<br>\n line two'), 'line one line two');
    });
  });

  group('the list', () {
    final list = BreachList(parseBreaches(jsonEncode(someBreaches())));

    test('is kept newest first, by the day each was added', () {
      expect(list.breaches.map((b) => b.name), [
        'Bromcom',
        'CornerShop',
        'LinkedInScrape',
        'Collection1',
        'LinkedIn',
        'Adobe',
      ]);
      expect(list.marker, 'Bromcom|2026-11-23T06:36:04.000Z');
      expect(BreachList(const []).marker, isNull);
    });

    test('offers one service per site, by name, under its plain name', () {
      expect(list.services.map((s) => s.name), [
        'Adobe',
        'Bromcom',
        'Corner Shop',
        // Not "LinkedIn Scraped Data (2021)".
        'LinkedIn',
      ]);
      final linkedin = list.services.last;
      expect(linkedin.domain, 'linkedin.com');
      expect(linkedin.breaches.map((b) => b.name), [
        'LinkedInScrape',
        'LinkedIn',
      ]);
      // Data that belongs to no service cannot be picked.
      expect(list.services.any((s) => s.name.contains('Collection')), isFalse);
    });

    test('finds every breach of one service', () {
      expect(list.of('linkedin.com').map((b) => b.name), [
        'LinkedInScrape',
        'LinkedIn',
      ]);
      expect(list.of('www2.adobe.com').map((b) => b.name), ['Adobe']);
      expect(list.of('nobody.example'), isEmpty);
    });
  });
}
