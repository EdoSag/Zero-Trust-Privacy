import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_trust_core/zero_trust_core.dart';
import 'package:zerotrust_privacy/breaches/breach.dart';
import 'package:zerotrust_privacy/breaches/breach_providers.dart';
import 'package:zerotrust_privacy/breaches/watched_service.dart';

import 'support/fake_breaches.dart';

void main() {
  final added = DateTime(2026, 11, 28, 12);

  group('what is stored', () {
    test('a watched service goes into the store and comes back', () async {
      final store = InMemoryItemStore();
      const service = WatchedService(
        id: 'watch-0123456789abcdef',
        domain: 'adobe.com',
        name: 'Adobe',
        addedAt: 1764324000000,
        handled: {'Adobe'},
      );
      await store.put(
        LocalItem(
          itemId: service.id,
          updatedAt: DateTime.utc(2026, 11, 28),
          json: watchCollection.encode(service),
        ),
      );
      final back = await watchCollection.get(store, service.id);
      expect(back!.domain, 'adobe.com');
      expect(back.name, 'Adobe');
      expect(back.addedAt, 1764324000000);
      expect(back.handled, {'Adobe'});
      // Stored as the `watch` kind of the Privacy app, apart from the
      // phone's own choices.
      expect((await store.get(service.id))!.json!['kind'], 'watch');
    });

    test('the part the server can read never names the service', () {
      // The item's id is stored as plain text; what is inside is sealed.
      final ids = {for (var i = 0; i < 50; i++) WatchedService.newId()};
      expect(ids, hasLength(50));
      for (final id in ids) {
        expect(id, matches(RegExp(r'^watch-[0-9a-f]{16}$')));
      }
      const service = WatchedService(
        id: 'watch-0123456789abcdef',
        domain: 'adobe.com',
        name: 'Adobe',
      );
      expect(watchCollection.idOf(service), isNot(contains('adobe')));
    });

    test('an item written by something else is read as far as it goes', () {
      final service = WatchedService.fromJson('watch-1', {
        'domain': 'HTTPS://www.Adobe.com/',
        'name': '  ',
        'addedAt': 'yesterday',
        'handled': ['Adobe', 3, null],
      }, DateTime.utc(2026));
      expect(service.domain, 'adobe.com');
      // No name: the site stands in.
      expect(service.name, 'adobe.com');
      expect(service.addedAt, 0);
      expect(service.handled, {'Adobe'});

      final broken = WatchedService.fromJson('watch-2', {
        'domain': 7,
      }, DateTime.utc(2026));
      expect(broken.domain, '');
    });
  });

  group('changing what is watched', () {
    late MemoryWatch repository;
    late ProviderContainer container;

    setUp(() {
      repository = MemoryWatch();
      container = ProviderContainer(
        overrides: [watchRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);
      container.listen(watchedServicesProvider, (_, _) {});
    });

    WatchController controller() => container.read(watchControllerProvider);
    Future<List<WatchedService>> watched() async {
      // The store tells of a change a moment after it was made.
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(Duration.zero);
      }
      return container.read(watchedServicesProvider).value ?? const [];
    }

    test('a service is added once, however often it is tapped', () async {
      await Future.wait([
        controller().add('adobe.com', 'Adobe', now: added),
        controller().add('adobe.com', 'Adobe', now: added),
      ]);
      await controller().add('adobe.com', 'Adobe again', now: added);
      final services = await watched();
      expect(services, hasLength(1));
      expect(services.single.name, 'Adobe');
      expect(services.single.addedAt, added.millisecondsSinceEpoch);
      expect(services.single.handled, isEmpty);
      expect(repository.saves, 1);
    });

    test('services come back by name', () async {
      await controller().add('linkedin.com', 'LinkedIn', now: added);
      await controller().add('adobe.com', 'adobe', now: added);
      await controller().add('bromcom.com', 'Bromcom', now: added);
      expect((await watched()).map((s) => s.name), [
        'adobe',
        'Bromcom',
        'LinkedIn',
      ]);
    });

    test('two quick marks are both kept', () async {
      await controller().add('linkedin.com', 'LinkedIn', now: added);
      final service = (await watched()).single;
      // Both start from the same, older copy of the service.
      await Future.wait([
        controller().setHandled(service, ['LinkedIn'], true),
        controller().setHandled(service, ['LinkedInScrape'], true),
      ]);
      expect((await watched()).single.handled, {'LinkedIn', 'LinkedInScrape'});

      await controller().setHandled(service, ['LinkedIn'], false);
      expect((await watched()).single.handled, {'LinkedInScrape'});
    });

    test(
      'a mark made on another phone is kept by the next mark here',
      () async {
        await controller().add('linkedin.com', 'LinkedIn', now: added);
        final onScreen = (await watched()).single;
        await controller().setHandled(onScreen, ['LinkedIn'], true);
        await watched();
        // Another phone marks a second breach; the change syncs in.
        final synced = (await watched()).single.withHandled({
          'LinkedIn',
          'LinkedInScrape',
        });
        repository.put([synced]);
        await watched();

        // A page that still holds the copy from before marks a third.
        await controller().setHandled(onScreen, ['Third'], true);
        expect((await watched()).single.handled, {
          'LinkedIn',
          'LinkedInScrape',
          'Third',
        });

        // And a mark taken off on the other phone stays off.
        repository.put([
          synced.withHandled({'LinkedInScrape', 'Third'}),
        ]);
        await watched();
        await controller().setHandled(onScreen, ['Fourth'], true);
        expect((await watched()).single.handled, {
          'LinkedInScrape',
          'Third',
          'Fourth',
        });
      },
    );

    test('a store that reports a write early hides no later change', () async {
      repository.slow = true;
      await controller().add('linkedin.com', 'LinkedIn', now: added);
      final onScreen = (await watched()).single;
      await controller().setHandled(onScreen, ['LinkedIn'], true);
      repository.put([
        (await watched()).single.withHandled({'LinkedIn', 'LinkedInScrape'}),
      ]);
      await watched();
      await controller().setHandled(onScreen, ['Third'], true);
      expect((await watched()).single.handled, {
        'LinkedIn',
        'LinkedInScrape',
        'Third',
      });
      // Still once only, with the first write long reported.
      await controller().add('linkedin.com', 'LinkedIn', now: added);
      expect(await watched(), hasLength(1));
    });

    test('a removed service can be added again, as new', () async {
      await controller().add('adobe.com', 'Adobe', now: added);
      final first = (await watched()).single;
      await controller().setHandled(first, ['Adobe'], true);
      await controller().remove(first);
      expect(await watched(), isEmpty);
      // A late mark for what is gone brings nothing back.
      await controller().setHandled(first, ['Adobe'], true);
      expect(await watched(), isEmpty);

      await controller().add('adobe.com', 'Adobe', now: added);
      final second = (await watched()).single;
      expect(second.id, isNot(first.id));
      expect(second.handled, isEmpty);
    });

    test('a change that cannot be saved is told and loses nothing', () async {
      await controller().add('adobe.com', 'Adobe', now: added);
      final service = (await watched()).single;
      repository.failure = StateError('offline');
      await expectLater(
        controller().setHandled(service, ['Adobe'], true),
        throwsStateError,
      );
      await expectLater(
        controller().add('bromcom.com', 'Bromcom', now: added),
        throwsStateError,
      );
      repository.failure = null;
      // The next change is not held up by the one that failed.
      await controller().setHandled(service, ['Adobe'], true);
      expect((await watched()).single.handled, {'Adobe'});
    });

    test('a service saved without a site is left out', () async {
      repository.put(const [
        WatchedService(id: 'watch-a', domain: '', name: 'Nothing'),
        WatchedService(id: 'watch-b', domain: 'adobe.com', name: 'Adobe'),
      ]);
      expect((await watched()).map((s) => s.id), ['watch-b']);
    });
  });

  group('held against the list', () {
    final list = BreachList(parseBreaches(jsonEncode(someBreaches())));
    const adobeService = WatchedService(
      id: 'watch-a',
      domain: 'adobe.com',
      name: 'Adobe',
    );
    const linkedInService = WatchedService(
      id: 'watch-l',
      domain: 'linkedin.com',
      name: 'LinkedIn',
      handled: {'LinkedIn'},
    );
    const quiet = WatchedService(
      id: 'watch-q',
      domain: 'quiet.example',
      name: 'Quiet',
    );

    test('every breach not dealt with is open, the newest first', () {
      final watch = BreachWatch(
        list: list,
        services: const [adobeService, linkedInService, quiet],
      );
      expect(watch.of(linkedInService).map((b) => b.name), [
        'LinkedInScrape',
        'LinkedIn',
      ]);
      expect(watch.openOf(linkedInService).map((b) => b.name), [
        'LinkedInScrape',
      ]);
      expect(watch.of(quiet), isEmpty);
      expect(watch.open.map((o) => '${o.service.name}:${o.breach.name}'), [
        'LinkedIn:LinkedInScrape',
        'Adobe:Adobe',
      ]);
      expect(watch.service('watch-q'), same(quiet));
      expect(watch.service('watch-x'), isNull);
    });

    test('without the list nothing is open', () {
      final watch = BreachWatch(list: null, services: const [adobeService]);
      expect(watch.of(adobeService), isEmpty);
      expect(watch.open, isEmpty);
    });

    test('a mark for a breach that left the list does no harm', () {
      final watch = BreachWatch(
        list: list,
        services: [
          adobeService.withHandled({'Adobe', 'Gone'}),
        ],
      );
      expect(watch.open, isEmpty);
    });
  });
}
