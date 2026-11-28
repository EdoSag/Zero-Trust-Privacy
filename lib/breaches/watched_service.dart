import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import 'breach.dart';

/// A service the user says they use, and the breaches of it they have
/// already dealt with.
///
/// One item per service, sealed with the account's key before it is stored
/// or synced (`app = 'privacy'`, `kind` watch), so the list follows the
/// account to its other phones. The item's id is the only part the server
/// can read, so it is random: the service's name is inside the sealed part.
class WatchedService {
  const WatchedService({
    required this.id,
    required this.domain,
    required this.name,
    this.addedAt = 0,
    this.handled = const {},
  });

  factory WatchedService.fromJson(
    String id,
    Map<String, Object?> json,
    DateTime updatedAt,
  ) {
    final domain = json['domain'];
    final name = json['name'];
    final added = json['addedAt'];
    final handled = json['handled'];
    final site = domain is String ? normalDomain(domain) ?? '' : '';
    return WatchedService(
      id: id,
      domain: site,
      name: name is String && name.trim().isNotEmpty ? name.trim() : site,
      addedAt: added is int ? added : 0,
      handled: {
        if (handled is List)
          for (final item in handled)
            if (item is String) item,
      },
    );
  }

  /// `watch-` and sixteen random characters.
  final String id;

  /// The service's site, the way the list of breaches writes it.
  final String domain;
  final String name;
  final int addedAt;

  /// [Breach.name]s the user marked "I dealt with this".
  final Set<String> handled;

  Map<String, Object?> toJson() => {
    'domain': domain,
    'name': name,
    'addedAt': addedAt,
    'handled': handled.toList()..sort(),
  };

  WatchedService withHandled(Set<String> handled) => WatchedService(
    id: id,
    domain: domain,
    name: name,
    addedAt: addedAt,
    handled: handled,
  );

  static final _random = Random.secure();

  static String newId() {
    const hex = '0123456789abcdef';
    return 'watch-${[for (var i = 0; i < 16; i++) hex[_random.nextInt(16)]].join()}';
  }
}

final watchCollection = ZtCollection<WatchedService>(
  kind: 'watch',
  fromJson: WatchedService.fromJson,
  toJson: (service) => service.toJson(),
  idOf: (service) => service.id,
);

/// Where the watched services are kept. The real one is the account's
/// encrypted store; tests keep them in memory.
abstract class WatchRepository {
  /// The services, now and after every change.
  Stream<List<WatchedService>> watch();
  Future<void> save(WatchedService service);
  Future<void> remove(String id);
}

class VaultWatchRepository implements WatchRepository {
  VaultWatchRepository(this._ref);
  final Ref _ref;

  @override
  Stream<List<WatchedService>> watch() async* {
    final store = await _ref.read(ztLocalStoreProvider.future);
    if (store is ZtLocalStore) {
      yield* watchCollection.watch(store);
    } else {
      yield await watchCollection.list(store);
    }
  }

  @override
  Future<void> save(WatchedService service) async => watchCollection.save(
    _ref.read(ztSyncControllerProvider.notifier),
    await _ref.read(ztLocalStoreProvider.future),
    service,
  );

  @override
  Future<void> remove(String id) =>
      watchCollection.delete(_ref.read(ztSyncControllerProvider.notifier), id);
}

final watchRepositoryProvider = Provider<WatchRepository>((ref) {
  // The account's store is closed when the app locks and opened again when
  // it unlocks, and another account has another store: start over each time.
  ref.watch(ztLocalStoreProvider);
  return VaultWatchRepository(ref);
});

/// The services the user watches, by name. A service saved without a
/// site's name (by something that is not this app) is left out.
final watchedServicesProvider = StreamProvider<List<WatchedService>>(
  (ref) => ref
      .watch(watchRepositoryProvider)
      .watch()
      .map(
        (all) =>
            all.where((service) => service.domain.isNotEmpty).toList()
              ..sort(byName),
      ),
);

int byName(WatchedService a, WatchedService b) {
  final name = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return name != 0 ? name : a.id.compareTo(b.id);
}

final watchControllerProvider = Provider<WatchController>((ref) {
  // What was last written belongs to one store; never carry it to another.
  ref.watch(watchRepositoryProvider);
  return WatchController(ref);
});

/// Changes what is watched. A change to a service is written whole, on top
/// of the one before it: two quick taps are two changes, never one lost.
class WatchController {
  WatchController(this._ref);
  final Ref _ref;

  /// What this controller last wrote, by id. The store reports a write a
  /// moment later, so the next change builds on this.
  final _written = <String, WatchedService>{};
  final _removed = <String>{};
  Future<void> _last = Future.value();

  Future<T> _inTurn<T>(Future<T> Function() change) {
    final done = _last.then((_) => change());
    // The next change waits for this one whether or not it worked.
    _last = done.then((_) {}, onError: (_) {});
    return done;
  }

  Future<List<WatchedService>> get _now async {
    final stored = await _ref.read(watchedServicesProvider.future);
    return [
      for (final service in stored)
        if (!_removed.contains(service.id)) _written[service.id] ?? service,
      for (final service in _written.values)
        if (!stored.any((s) => s.id == service.id)) service,
    ];
  }

  /// Starts watching the service at [domain]. Watching the same site twice
  /// changes nothing.
  Future<void> add(String domain, String name, {required DateTime now}) =>
      _inTurn(() async {
        if ((await _now).any((service) => service.domain == domain)) return;
        final service = WatchedService(
          id: WatchedService.newId(),
          domain: domain,
          name: name,
          addedAt: now.millisecondsSinceEpoch,
        );
        await _ref.read(watchRepositoryProvider).save(service);
        _written[service.id] = service;
      });

  Future<void> remove(WatchedService service) => _inTurn(() async {
    await _ref.read(watchRepositoryProvider).remove(service.id);
    _written.remove(service.id);
    _removed.add(service.id);
  });

  /// "I dealt with this" and back, for the breaches named.
  Future<void> setHandled(
    WatchedService service,
    Iterable<String> breaches,
    bool handled,
  ) => _inTurn(() async {
    if (_removed.contains(service.id)) return;
    final now = _written[service.id] ?? service;
    final next = {...now.handled};
    handled ? next.addAll(breaches) : next.removeAll(breaches);
    final changed = now.withHandled(next);
    await _ref.read(watchRepositoryProvider).save(changed);
    _written[service.id] = changed;
  });
}
