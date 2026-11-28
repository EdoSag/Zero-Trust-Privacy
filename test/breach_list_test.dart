import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zerotrust_privacy/breaches/breach.dart';
import 'package:zerotrust_privacy/breaches/breach_providers.dart';
import 'package:zerotrust_privacy/breaches/breach_source.dart';
import 'package:zerotrust_privacy/breaches/breach_store.dart';

import 'support/fake_breaches.dart';

/// The list's controller with stand-ins around it.
class Lists {
  final source = FakeBreachSource();
  final store = MemoryBreachStore();
  DateTime now = DateTime(2026, 11, 28, 12);
  ProviderContainer? _container;

  int get nowMs => now.millisecondsSinceEpoch;

  /// As if the list had been downloaded [age] ago and looked at again
  /// [checked] ago.
  void keep({required Duration age, Duration? checked, String? body}) {
    final fetched = now.subtract(age).millisecondsSinceEpoch;
    store.kept = KeptBreaches(
      body: body ?? jsonEncode(source.list),
      fetchedAt: fetched,
      checkedAt: checked == null
          ? fetched
          : now.subtract(checked).millisecondsSinceEpoch,
    );
    store.saves = 0;
  }

  /// Opens the app: reads what was kept, and looks for news when due.
  Future<BreachListState> open() async {
    _container?.dispose();
    final container = _container = ProviderContainer(
      overrides: [
        breachSourceProvider.overrideWithValue(source),
        breachStoreProvider.overrideWith((ref) async => store),
        breachParserProvider.overrideWithValue(
          (body) async => parseBreaches(body),
        ),
        breachClockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
    container.listen(breachListProvider, (_, _) {});
    return settle();
  }

  BreachListState get state => _container!.read(breachListProvider);
  BreachListController get controller =>
      _container!.read(breachListProvider.notifier);

  Future<BreachListState> settle() async {
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return state;
  }
}

void main() {
  late Lists lists;
  setUp(() => lists = Lists());

  group('before the first download', () {
    test('Have I Been Pwned is never asked', () async {
      final state = await lists.open();
      expect(state.ready, isTrue);
      expect(state.list, isNull);
      expect(state.busy, isFalse);
      expect(state.problem, isNull);
      await lists.controller.lookForNew();
      expect(lists.source.allAsked, 0);
      expect(lists.source.latestAsked, 0);
    });

    test('the download brings the list and keeps it on the phone', () async {
      await lists.open();
      expect(await lists.controller.fetch(), isTrue);
      final state = lists.state;
      expect(state.list!.breaches, hasLength(6));
      expect(state.fetchedAt, lists.nowMs);
      expect(state.busy, isFalse);
      expect(lists.source.allAsked, 1);
      expect(lists.store.kept!.fetchedAt, lists.nowMs);
      expect(lists.store.kept!.checkedAt, lists.nowMs);
      expect(parseBreaches(lists.store.kept!.body), hasLength(6));
    });

    test('a failed download says why and leaves nothing behind', () async {
      await lists.open();
      lists.source.failure = const BreachSourceFailure('answer 503');
      expect(await lists.controller.fetch(), isFalse);
      expect(lists.state.list, isNull);
      expect(lists.state.problem, 'answer 503');
      expect(lists.store.kept, isNull);

      // The next try works and the complaint is gone.
      lists.source.failure = null;
      expect(await lists.controller.fetch(), isTrue);
      expect(lists.state.problem, isNull);
      expect(lists.state.list, isNotNull);
    });

    test('an answer that is not the list is refused', () async {
      await lists.open();
      lists.source.list = [];
      expect(await lists.controller.fetch(), isFalse);
      expect(lists.state.problem, 'an empty list');
      expect(lists.store.kept, isNull);
    });
  });

  group('once the list is on the phone', () {
    test('it is shown at once, with no question, for a day', () async {
      lists.keep(age: const Duration(hours: 23));
      final state = await lists.open();
      expect(state.list!.breaches, hasLength(6));
      expect(state.fetchedAt, lists.store.kept!.fetchedAt);
      expect(lists.source.allAsked, 0);
      expect(lists.source.latestAsked, 0);
      expect(lists.store.saves, 0);
    });

    test(
      'after a day one small question is enough when nothing is new',
      () async {
        lists.keep(age: const Duration(hours: 25));
        final fetched = lists.store.kept!.fetchedAt;
        final state = await lists.open();
        expect(lists.source.latestAsked, 1);
        expect(lists.source.allAsked, 0);
        expect(state.list!.breaches, hasLength(6));
        // The list keeps its date; only the day of the last look moves.
        expect(lists.store.kept!.fetchedAt, fetched);
        expect(lists.store.kept!.checkedAt, lists.nowMs);
        expect(state.fetchedAt, fetched);

        // Opened again an hour later: not asked again.
        lists.now = lists.now.add(const Duration(hours: 1));
        await lists.open();
        expect(lists.source.latestAsked, 1);
      },
    );

    test('a new breach in the list brings the whole list again', () async {
      lists.keep(age: const Duration(hours: 25));
      lists.source.list = [
        ...someBreaches(),
        breachJson(
          'Fresh',
          domain: 'fresh.example',
          added: '2026-11-28T08:00:00Z',
        ),
      ];
      final state = await lists.open();
      expect(lists.source.latestAsked, 1);
      expect(lists.source.allAsked, 1);
      expect(state.list!.breaches.first.name, 'Fresh');
      expect(state.fetchedAt, lists.nowMs);
      expect(parseBreaches(lists.store.kept!.body), hasLength(7));
    });

    test(
      'after a week the whole list is fetched even with nothing new',
      () async {
        lists.keep(
          age: const Duration(days: 7, hours: 1),
          checked: const Duration(hours: 25),
        );
        final state = await lists.open();
        // No small question first: the list is fetched anyway.
        expect(lists.source.latestAsked, 0);
        expect(lists.source.allAsked, 1);
        expect(state.fetchedAt, lists.nowMs);
      },
    );

    test('a look that fails keeps the list and says why', () async {
      lists.keep(age: const Duration(days: 3));
      final kept = lists.store.kept!;
      lists.source.failure = const BreachSourceFailure('no answer in time');
      final state = await lists.open();
      expect(state.list!.breaches, hasLength(6));
      expect(state.problem, 'no answer in time');
      expect(state.busy, isFalse);
      // Not marked as looked at: the next opening tries again.
      expect(lists.store.kept!.checkedAt, kept.checkedAt);
      lists.source.failure = null;
      await lists.open();
      expect(lists.source.latestAsked, 2);
      expect(lists.state.problem, isNull);
    });

    test('an empty answer never replaces a good list', () async {
      lists.keep(age: const Duration(days: 8));
      final body = lists.store.kept!.body;
      lists.source.list = [];
      // The stand-in cannot name the newest of nothing: ask for all.
      final state = await lists.open();
      expect(state.list!.breaches, hasLength(6));
      expect(state.problem, 'an empty list');
      expect(lists.store.kept!.body, body);
    });

    test('a clock set back does not stop the daily look', () async {
      // The last look seems to lie two days in the future.
      lists.keep(age: const Duration(days: -2));
      await lists.open();
      expect(lists.source.allAsked + lists.source.latestAsked, 1);
    });

    test('a kept list that cannot be read counts as none', () async {
      lists.keep(age: const Duration(days: 2), body: '{"half":');
      final state = await lists.open();
      expect(state.ready, isTrue);
      expect(state.list, isNull);
      // And so nothing is asked before the user downloads it again.
      expect(lists.source.allAsked + lists.source.latestAsked, 0);
    });

    test('asking twice at once asks once', () async {
      lists.keep(age: const Duration(hours: 2));
      await lists.open();
      final both = await Future.wait([
        lists.controller.fetch(),
        lists.controller.fetch(),
      ]);
      expect(both, [true, false]);
      expect(lists.source.allAsked, 1);
    });

    test(
      'looking again when the app comes back is held to once a day',
      () async {
        lists.keep(age: const Duration(hours: 2));
        await lists.open();
        await lists.controller.lookForNew();
        expect(lists.source.latestAsked, 0);
        lists.now = lists.now.add(const Duration(hours: 23));
        await lists.controller.lookForNew();
        expect(lists.source.latestAsked, 1);
        await lists.controller.lookForNew();
        expect(lists.source.latestAsked, 1);
      },
    );
  });

  group('the file on the phone', () {
    late Directory folder;
    setUp(() => folder = Directory.systemTemp.createTempSync('zt_breaches'));
    tearDown(() => folder.deleteSync(recursive: true));

    test('gives back what was saved', () async {
      final store = FileBreachStore(FileBreachStore.fileIn(folder));
      expect(await store.load(), isNull);
      final body = jsonEncode(someBreaches());
      await store.save(
        KeptBreaches(body: body, fetchedAt: 1700, checkedAt: 1800),
      );
      final back = await FileBreachStore(FileBreachStore.fileIn(folder)).load();
      expect(back!.body, body);
      expect(back.fetchedAt, 1700);
      expect(back.checkedAt, 1800);
      // Nothing half written is left beside it.
      expect(folder.listSync().map((f) => f.uri.pathSegments.last), [
        'zt_privacy_breach_list.json',
      ]);
    });

    test('a damaged file counts as none', () async {
      final file = FileBreachStore.fileIn(folder);
      for (final text in [
        '',
        'no line end',
        '[1,2]\n[]',
        '{"fetchedAt":"x"}\n[]',
      ]) {
        file.writeAsStringSync(text);
        expect(await FileBreachStore(file).load(), isNull, reason: text);
      }
    });

    test('names no account and nothing the user picked', () async {
      // The file is a copy of a public list: the same on every phone.
      final file = FileBreachStore.fileIn(folder);
      await FileBreachStore(
        file,
      ).save(const KeptBreaches(body: '[]', fetchedAt: 1, checkedAt: 2));
      expect(file.readAsStringSync(), '{"fetchedAt":1,"checkedAt":2}\n[]');
    });
  });
}
