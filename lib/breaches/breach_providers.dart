import 'dart:async';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'breach.dart';
import 'breach_source.dart';
import 'breach_store.dart';
import 'watched_service.dart';

/// Asks Have I Been Pwned. Tests put their own here.
final breachSourceProvider = Provider<BreachSource>((ref) => HibpSource());

/// The file the list is kept in between two runs of the app.
final breachStoreProvider = FutureProvider<BreachStore>((ref) async {
  try {
    final folder = await getApplicationSupportDirectory();
    await folder.create(recursive: true);
    return FileBreachStore(FileBreachStore.fileIn(folder));
  } on Object {
    // No folder to keep the list in: it is fetched again after a restart.
    return MemoryBreachStore();
  }
});

/// The time, for the day-old and week-old rules. Tests set their own.
final breachClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Reads the list's text away from the screen's thread: it is about a
/// megabyte, and the app must never stutter over it.
final breachParserProvider = Provider<Future<List<Breach>> Function(String)>(
  (ref) =>
      (body) => Isolate.run(() => parseBreaches(body)),
);

/// The list is asked about at most once in this long.
const lookForNewAfter = Duration(hours: 24);

/// The whole list is fetched again after this long even when nothing new
/// was added, because entries already in it are sometimes corrected.
const fetchAgainAfter = Duration(days: 7);

/// Where the list of breaches stands.
class BreachListState {
  const BreachListState({
    this.ready = false,
    this.list,
    this.fetchedAt = 0,
    this.busy = false,
    this.problem,
  });

  /// What was kept on the phone has been read. Until then nothing is known.
  final bool ready;

  /// Null until the user downloads the list for the first time.
  final BreachList? list;

  /// When [list] was fetched.
  final int fetchedAt;

  /// Have I Been Pwned is being asked right now.
  final bool busy;

  /// Why the last question to Have I Been Pwned failed. Null after one
  /// that worked.
  final String? problem;
}

/// Keeps the list of breaches: read from the phone at once, and brought up
/// to date from Have I Been Pwned.
///
/// Nothing is asked of Have I Been Pwned before the user downloads the
/// list for the first time. After that the app looks for a newer list when
/// it is opened, at most once a day, with one small question.
class BreachListController extends Notifier<BreachListState> {
  _ListRun? _run;

  @override
  BreachListState build() {
    final stores = ref.watch(breachStoreProvider);
    _run = null;
    final store = stores.value;
    if (store == null) return const BreachListState();
    // A new run for every build: an old one must not write over this one.
    final run = _run = _ListRun(
      store: store,
      source: ref.watch(breachSourceProvider),
      parse: ref.watch(breachParserProvider),
      clock: ref.watch(breachClockProvider),
      tell: (next) => state = next,
    );
    ref.onDispose(run.stop);
    unawaited(run.open());
    return const BreachListState();
  }

  /// Fetches the whole list now: the first download, or the user asked to
  /// look again. True when it worked.
  Future<bool> fetch() async => await _run?.fetch() ?? false;

  /// Looks for a newer list when the last look was more than a day ago.
  Future<void> lookForNew() async => _run?.lookForNew();
}

final breachListProvider =
    NotifierProvider<BreachListController, BreachListState>(
      BreachListController.new,
    );

class _ListRun {
  _ListRun({
    required this.store,
    required this.source,
    required this.parse,
    required this.clock,
    required this.tell,
  });

  final BreachStore store;
  final BreachSource source;
  final Future<List<Breach>> Function(String) parse;
  final DateTime Function() clock;
  final void Function(BreachListState) tell;

  bool _stopped = false;
  bool _asking = false;
  KeptBreaches? _kept;
  BreachList? _list;
  String? _problem;

  void stop() => _stopped = true;

  int get _now => clock().millisecondsSinceEpoch;

  void _tell({bool busy = false}) {
    if (_stopped) return;
    tell(
      BreachListState(
        ready: true,
        list: _list,
        fetchedAt: _kept?.fetchedAt ?? 0,
        busy: busy,
        problem: _problem,
      ),
    );
  }

  Future<void> open() async {
    final kept = await store.load();
    if (_stopped) return;
    if (kept != null) {
      try {
        final list = BreachList(await parse(kept.body));
        if (_stopped) return;
        if (list.breaches.isNotEmpty) {
          _kept = kept;
          _list = list;
        }
      } on Object {
        // What was kept cannot be read: as if nothing was kept.
      }
    }
    _tell();
    await lookForNew();
  }

  Future<void> lookForNew() async {
    final kept = _kept;
    final list = _list;
    // Never before the user downloaded the list themselves.
    if (_stopped || _asking || kept == null || list == null) return;
    final now = _now;
    // A clock set back makes the last look seem to lie in the future:
    // look again then.
    final since = now - kept.checkedAt;
    if (since >= 0 && since < lookForNewAfter.inMilliseconds) return;
    _asking = true;
    _tell(busy: true);
    try {
      final age = now - kept.fetchedAt;
      var same = age >= 0 && age < fetchAgainAfter.inMilliseconds;
      if (same) {
        final latest = parseBreach(await source.latestBreach());
        same = latest != null && BreachList.markerOf(latest) == list.marker;
      }
      if (_stopped) return;
      if (same) {
        await _keep(kept.checked(now));
        _problem = null;
      } else {
        await _fetchAll();
      }
    } on BreachSourceFailure catch (e) {
      _problem = e.reason;
    } on Object catch (e) {
      _problem = '$e';
    } finally {
      _asking = false;
      _tell();
    }
  }

  Future<bool> fetch() async {
    if (_stopped || _asking) return false;
    _asking = true;
    _tell(busy: true);
    try {
      await _fetchAll();
      return _problem == null;
    } on BreachSourceFailure catch (e) {
      _problem = e.reason;
      return false;
    } on Object catch (e) {
      _problem = '$e';
      return false;
    } finally {
      _asking = false;
      _tell();
    }
  }

  Future<void> _fetchAll() async {
    final body = await source.allBreaches();
    final List<Breach> breaches;
    try {
      breaches = await parse(body);
    } on Object {
      throw const BreachSourceFailure('an answer that is not the list');
    }
    // An empty answer never replaces a list that was good.
    if (breaches.isEmpty) throw const BreachSourceFailure('an empty list');
    if (_stopped) return;
    final now = _now;
    _list = BreachList(breaches);
    _problem = null;
    await _keep(KeptBreaches(body: body, fetchedAt: now, checkedAt: now));
  }

  Future<void> _keep(KeptBreaches kept) async {
    _kept = kept;
    try {
      await store.save(kept);
    } on Object {
      // Kept in memory for this run; fetched again after a restart.
    }
  }
}

/// A breach of a watched service that the user has not dealt with.
class OpenBreach {
  const OpenBreach(this.service, this.breach);
  final WatchedService service;
  final Breach breach;
}

/// The watched services held against the list.
class BreachWatch {
  BreachWatch({required this.list, required this.services});

  /// Null until the list was downloaded.
  final BreachList? list;
  final List<WatchedService> services;

  WatchedService? service(String id) {
    for (final service in services) {
      if (service.id == id) return service;
    }
    return null;
  }

  /// Every known breach of [service], newest first.
  List<Breach> of(WatchedService service) =>
      list?.of(service.domain) ?? const [];

  List<Breach> openOf(WatchedService service) => [
    for (final breach in of(service))
      if (!service.handled.contains(breach.name)) breach,
  ];

  /// What is left to deal with, the breach added last first.
  late final List<OpenBreach> open =
      [
        for (final service in services)
          for (final breach in openOf(service)) OpenBreach(service, breach),
      ]..sort((a, b) {
        final added = (b.breach.addedAt?.millisecondsSinceEpoch ?? 0).compareTo(
          a.breach.addedAt?.millisecondsSinceEpoch ?? 0,
        );
        return added != 0 ? added : byName(a.service, b.service);
      });
}

final breachWatchProvider = Provider<BreachWatch>(
  (ref) => BreachWatch(
    list: ref.watch(breachListProvider.select((state) => state.list)),
    services: ref.watch(watchedServicesProvider).value ?? const [],
  ),
);
