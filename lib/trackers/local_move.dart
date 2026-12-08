import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:zero_trust_core/zero_trust_core.dart';

import '../daily/daily_check.dart';
import 'scan_cache.dart';

/// Where the scan results are kept. Tests use a folder of their own.
final scanFolderProvider = Provider<Future<Directory> Function()>(
  (ref) => getApplicationSupportDirectory,
);

/// Opens the data kept without an account, as Core does by default.
/// Tests override it.
final localStoreOpenerProvider =
    Provider<Future<LocalMoveSource> Function(Uint8List dek)>((ref) {
  final appId = ref.watch(ztAppConfigProvider.select((c) => c.dataAppId));
  return (dek) async {
    final appKey = await KeyHierarchy.appKey(dek, appId);
    try {
      final path =
          await ZtLocalStore.pathFor(appId: appId, userId: ztLocalOwnerId);
      final store = await ZtLocalStore.open(appKey: appKey, path: path);
      return LocalMoveSource(
        store: store,
        files: await FileAttachmentCache.forAccount(
            appId: appId, userId: ztLocalOwnerId),
        close: store.close,
        erase: () async {
          await ZtLocalStore.deleteFiles(path);
          await FileAttachmentCache.deleteFor(
              appId: appId, userId: ztLocalOwnerId);
        },
      );
    } finally {
      appKey.fillRange(0, appKey.length, 0);
    }
  };
});

/// Core's move of data kept without an account into the account, plus what
/// Privacy keeps outside its items: the scan results and score history
/// (sealed files, never synced) and the daily check's choice. They become
/// the account's when the move opens the data on this device, and the
/// ones without an account go once the move is done. Overrides
/// `ztLocalMoveSourceProvider` in main.dart.
final privacyLocalMoveSourceProvider =
    Provider<Future<LocalMoveSource> Function(Uint8List dek)>((ref) {
  final open = ref.watch(localStoreOpenerProvider);
  return (dek) async {
    final appId = ref.read(ztAppConfigProvider).dataAppId;
    final localAppKey = await KeyHierarchy.appKey(dek, appId);
    final source = await open(dek);
    final vault = ref.read(vaultControllerProvider);
    final userId = ref.read(ztSignedInUserIdProvider);
    if (vault is! VaultUnlocked || vault.local || userId == null) {
      localAppKey.fillRange(0, localAppKey.length, 0);
      return source;
    }
    final accountAppKey = Uint8List.fromList(vault.appKey);
    try {
      await SealedFileScanCache.adoptLocal(
        folder: await ref.read(scanFolderProvider)(),
        userId: userId,
        localAppKey: localAppKey,
        accountAppKey: accountAppKey,
      );
    } on Object {
      // Only a cache: the apps are read again.
    } finally {
      localAppKey.fillRange(0, localAppKey.length, 0);
      accountAppKey.fillRange(0, accountAppKey.length, 0);
    }
    return LocalMoveSource(
      store: source.store,
      files: source.files,
      close: source.close,
      erase: () async {
        await source.erase();
        try {
          await SealedFileScanCache.removeLocal(
            await ref.read(scanFolderProvider)(),
          );
        } on Object {
          // No folder: nothing was kept.
        }
        // The daily check, switched on without an account, stays on.
        final store = ref.read(privacyPreferencesProvider);
        if (await DailyCheckStore.userOf(store) == ztLocalOwnerId) {
          await store.write(DailyCheckStore.user, userId);
        }
      },
    );
  };
});
