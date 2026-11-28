import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:zerotrust_privacy/app_info.dart';
import 'package:zerotrust_privacy/breaches/breach_source.dart';

import 'support/fake_breaches.dart';

void main() {
  group('asking Have I Been Pwned', () {
    late List<http.Request> asked;
    late http.Response Function(http.Request) answer;
    late HibpSource source;

    setUp(() {
      asked = [];
      answer = (_) => http.Response('[]', 200);
      source = HibpSource(
        client: MockClient((request) async {
          asked.add(request);
          return answer(request);
        }),
      );
    });

    test('the three addresses, none with anything about the user', () async {
      await source.allBreaches();
      await source.latestBreach();
      await source.passwordRange('5BAA6');
      expect(asked.map((r) => '${r.method} ${r.url}'), [
        'GET https://haveibeenpwned.com/api/v3/breaches',
        'GET https://haveibeenpwned.com/api/v3/latestBreach',
        'GET https://api.pwnedpasswords.com/range/5BAA6',
      ]);
      for (final request in asked) {
        // Says which app asks, as the service requires, and nothing else.
        expect(
          request.headers['User-Agent'],
          'ZeroTrustPrivacy/$appVersion (+https://zerotrust.bz)',
        );
        expect(request.headers.keys, isNot(contains('hibp-api-key')));
        expect(request.headers.keys, isNot(contains('Authorization')));
        expect(request.body, isEmpty);
        expect(request.url.query, isEmpty);
      }
      // Padding hides which five characters were asked about.
      expect(asked.last.headers['Add-Padding'], 'true');
      expect(asked.first.headers.keys, isNot(contains('Add-Padding')));
    });

    test('only five hex characters are ever sent for a password', () {
      for (final bad in ['5BAA', '5BAA61', '5baa6', 'ZZZZZ', '5BAA6/x', '']) {
        expect(() => source.passwordRange(bad), throwsArgumentError);
      }
      expect(asked, isEmpty);
    });

    test('an answer that is not "fine" is a failure with its number', () {
      answer = (_) => http.Response('slow down', 429);
      expect(
        source.allBreaches(),
        throwsA(
          isA<BreachSourceFailure>().having(
            (f) => f.reason,
            'reason',
            'answer 429',
          ),
        ),
      );
    });

    test('no connection is a failure, never a crash', () {
      source = HibpSource(
        client: MockClient((_) async => throw http.ClientException('offline')),
      );
      expect(source.latestBreach(), throwsA(isA<BreachSourceFailure>()));
    });

    test('an answer that never comes is given up on', () async {
      source = HibpSource(
        client: MockClient((_) => Completer<http.Response>().future),
        patience: const Duration(milliseconds: 50),
      );
      for (final ask in [source.latestBreach, source.allBreaches]) {
        await expectLater(
          ask(),
          throwsA(
            isA<BreachSourceFailure>().having(
              (f) => f.reason,
              'reason',
              'no answer in time',
            ),
          ),
        );
      }
    });

    test('text is read as UTF-8 whatever the answer claims', () async {
      answer = (_) => http.Response.bytes(
        [0x63, 0x61, 0x66, 0xC3, 0xA9],
        200,
        headers: {'content-type': 'application/json'},
      );
      expect(await source.allBreaches(), 'café');
    });
  });

  group('the password check', () {
    late FakeBreachSource source;
    setUp(() => source = FakeBreachSource());

    test('finds a password by the ending of its hash', () async {
      // The real numbers for the word "password".
      source.passwords['password'] = 52373976;
      expect(
        FakeBreachSource.hashOf('password'),
        '5BAA61E4C9B93F3F0682250B6CF8331B7EE68FD8',
      );
      expect(await timesBreached('password', source), 52373976);
      // Five characters left the phone, and nothing else.
      expect(source.ranges, ['5BAA6']);
    });

    test('a password in no breach is seen 0 times', () async {
      source.passwords['password'] = 5;
      expect(await timesBreached('correct horse battery staple', source), 0);
    });

    test('made-up padding lines count as not found', () async {
      // The fake's last line has a count of 0, like the real padding.
      final padded = _Answer(
        '${FakeBreachSource.hashOf('hunter2').substring(5)}:0\r\n'
        '003CD215739D7C1B2218670D26F81408237:2',
      );
      expect(await timesBreached('hunter2', padded), 0);
    });

    test('reads small letters, plain line ends and odd lines', () async {
      final ending = FakeBreachSource.hashOf('hunter2').substring(5);
      final answer = _Answer(
        'no colon here\n\n${ending.toLowerCase()} : 17\nXYZ:abc',
      );
      expect(await timesBreached('hunter2', answer), 17);
    });

    test('letters outside English are hashed as UTF-8', () async {
      source.passwords['סיסמה'] = 3;
      expect(await timesBreached('סיסמה', source), 3);
    });
  });
}

class _Answer implements BreachSource {
  _Answer(this.text);
  final String text;

  @override
  Future<String> passwordRange(String prefix) async => text;

  @override
  Future<String> allBreaches() => throw UnimplementedError();

  @override
  Future<String> latestBreach() => throw UnimplementedError();
}
