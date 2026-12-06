import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dns_check.dart';
import 'photo.dart';

/// Something shared to the app for one of its tools.
sealed class SharedItem {
  const SharedItem();
}

/// A photo shared from the gallery or the camera: its copy, or why there is
/// none.
class SharedPhoto extends SharedItem {
  const SharedPhoto(this.copy);
  final PhotoCopy copy;
}

/// A text shared from any app, usually with a link in it.
class SharedText extends SharedItem {
  const SharedText(this.text);
  final String text;
}

/// The Android side of the tools: PhotoTools.kt and DnsTest.kt, reached
/// through MainActivity.
abstract class ToolsSource {
  /// Fires when something is shared while the app is open.
  Stream<void> get shared;

  /// What was shared to the app and not taken yet, taken once.
  Future<SharedItem?> takeShared();

  /// Android's picker; null when it is closed without a photo.
  Future<PhotoCopy?> pickPhoto();

  Future<PhotoReading> readPhoto(String path);

  /// A copy of the photo without its details.
  Future<CleanPhoto?> cleanPhoto(String path, String? name);

  /// Hands the clean copy to another app. False when Android refused.
  Future<bool> sharePhoto(CleanPhoto photo);

  /// Android's "save as" screen. True saved, false failed, null closed.
  Future<bool?> savePhoto(CleanPhoto photo);

  /// Deletes the photo check's copies at [paths], or every copy when
  /// [paths] is null. Two photo checks can be open at once, so a page
  /// deletes only its own.
  Future<void> clearPhotos([List<String>? paths]);

  /// Looks up [hosts] with the phone's own DNS.
  Future<List<DnsAnswer>> resolve(List<String> hosts);
}

class ChannelToolsSource implements ToolsSource {
  ChannelToolsSource([MethodChannel? channel])
    : _channel = channel ?? const MethodChannel('zt_privacy/tools') {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'shared') _shared.add(null);
    });
  }

  final MethodChannel _channel;
  final _shared = StreamController<void>.broadcast();

  @override
  Stream<void> get shared => _shared.stream;

  @override
  Future<SharedItem?> takeShared() async {
    final map = await _channel.invokeMapMethod<Object?, Object?>('takeShared');
    if (map == null) return null;
    return switch (map['kind']) {
      'photo' => SharedPhoto(
        PhotoCopy.fromMap((map['copy'] as Map?) ?? const {}),
      ),
      'text' => SharedText(map['text'] as String? ?? ''),
      _ => null,
    };
  }

  @override
  Future<PhotoCopy?> pickPhoto() async {
    final map = await _channel.invokeMapMethod<Object?, Object?>('pickPhoto');
    return map == null ? null : PhotoCopy.fromMap(map);
  }

  @override
  Future<PhotoReading> readPhoto(String path) async {
    final map = await _channel.invokeMapMethod<Object?, Object?>('readPhoto', {
      'path': path,
    });
    return PhotoReading.fromMap(map ?? const {});
  }

  @override
  Future<CleanPhoto?> cleanPhoto(String path, String? name) async {
    final map = await _channel.invokeMapMethod<Object?, Object?>('cleanPhoto', {
      'path': path,
      'name': name,
    });
    return map == null ? null : CleanPhoto.fromMap(map);
  }

  @override
  Future<bool> sharePhoto(CleanPhoto photo) async {
    final map = await _channel.invokeMapMethod<Object?, Object?>('sharePhoto', {
      'path': photo.path,
      'mime': photo.mime,
    });
    return map?['ok'] == true;
  }

  @override
  Future<bool?> savePhoto(CleanPhoto photo) => _channel.invokeMethod<bool>(
    'savePhoto',
    {'path': photo.path, 'name': photo.name, 'mime': photo.mime},
  );

  @override
  Future<void> clearPhotos([List<String>? paths]) =>
      _channel.invokeMethod<void>('clearPhotos', {'paths': paths});

  @override
  Future<List<DnsAnswer>> resolve(List<String> hosts) async {
    final list = await _channel.invokeListMethod<Object?>('resolve', {
      'hosts': hosts,
    });
    return [
      for (final item in list ?? const [])
        if (item is Map) DnsAnswer.fromMap(item),
    ];
  }
}

final toolsSourceProvider = Provider<ToolsSource>(
  (ref) => ChannelToolsSource(),
);
