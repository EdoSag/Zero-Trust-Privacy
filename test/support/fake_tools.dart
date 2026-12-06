import 'dart:async';

import 'package:zerotrust_privacy/tools/dns_check.dart';
import 'package:zerotrust_privacy/tools/photo.dart';
import 'package:zerotrust_privacy/tools/tools_source.dart';

const photoCopy = PhotoCopy.made(
  path: '/cache/photo-check/1',
  name: 'PXL_20261206.jpg',
  size: 3400000,
);

/// What Android reads from a phone photo taken at the Western Wall with a
/// Pixel, with a motion photo's video after the picture.
PhotoReading pixelPhoto() => PhotoReading.fromMap({
  'ok': true,
  'kind': 'jpeg',
  'size': 3400000,
  'details': {
    'latitude': 31.77665,
    'longitude': 35.23441,
    'altitude': 742.4,
    'taken': '2026:12:06 09:38:12',
    'make': 'Google',
    'model': 'Pixel 10 Pro',
    'software': 'HDR+ 1.0',
    'makerNote': true,
  },
  'extras': ['xmp', 'appended'],
});

/// Stands in for PhotoTools.kt, DnsTest.kt and shares from other apps.
class FakeToolsSource implements ToolsSource {
  PhotoCopy? picked = photoCopy;
  int picks = 0;

  /// What reading each path gives.
  final Map<String, PhotoReading> readings = {photoCopy.path!: pixelPhoto()};

  /// What cleaning gives; its reading is in [readings] (none: no details).
  CleanPhoto? clean = const CleanPhoto(
    path: '/cache/photo-check/2.jpg',
    name: 'PXL_20261206-clean.jpg',
    mime: 'image/jpeg',
  );
  final cleaned = <String>[];

  /// While set and not completed, cleaning is still at work.
  Completer<void>? cleanGate;
  final sharedOut = <String>[];
  bool shareWorks = true;

  /// What the save screen answers.
  bool? saveAnswer = true;
  final saved = <String>[];
  int clears = 0;
  final clearedPaths = <String>[];

  /// How the phone's DNS answers, by name; a name not here is answered
  /// with an ordinary address.
  final Map<String, DnsAnswer> dns = {};
  final asked = <List<String>>[];

  SharedItem? _waiting;
  final _shared = StreamController<void>.broadcast();

  void share(SharedItem item) {
    _waiting = item;
    _shared.add(null);
  }

  set waiting(SharedItem item) => _waiting = item;

  @override
  Stream<void> get shared => _shared.stream;

  @override
  Future<SharedItem?> takeShared() async {
    final item = _waiting;
    _waiting = null;
    return item;
  }

  @override
  Future<PhotoCopy?> pickPhoto() async {
    picks++;
    return picked;
  }

  @override
  Future<PhotoReading> readPhoto(String path) async =>
      readings[path] ??
      PhotoReading.fromMap({'ok': true, 'kind': 'jpeg', 'details': {}});

  @override
  Future<CleanPhoto?> cleanPhoto(String path, String? name) async {
    cleaned.add(path);
    await cleanGate?.future;
    return clean;
  }

  @override
  Future<bool> sharePhoto(CleanPhoto photo) async {
    sharedOut.add(photo.path);
    return shareWorks;
  }

  @override
  Future<bool?> savePhoto(CleanPhoto photo) async {
    saved.add(photo.name);
    return saveAnswer;
  }

  @override
  Future<void> clearPhotos([List<String>? paths]) async {
    clears++;
    if (paths != null) clearedPaths.addAll(paths);
  }

  @override
  Future<List<DnsAnswer>> resolve(List<String> hosts) async {
    asked.add(hosts);
    return [
      for (final host in hosts)
        dns[host] ?? DnsAnswer(host: host, addresses: const ['203.0.113.7']),
    ];
  }

  /// A DNS service that refuses every tracker name.
  void blockTrackers({String answer = 'noAnswer'}) {
    for (final host in dnsTrackerHosts) {
      dns[host] = answer == 'zero'
          ? DnsAnswer(host: host, addresses: const ['0.0.0.0'])
          : DnsAnswer(host: host, error: answer);
    }
  }
}
