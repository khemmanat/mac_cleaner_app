import 'package:flutter/services.dart';

class NativeBridge {
  static const MethodChannel _ch = MethodChannel('cleaner.native');

  // ---------------------------
  // Folder picker (v1.1)
  // ---------------------------
  Future<String?> pickFolder() async {
    return _ch.invokeMethod<String>('pickFolder');
  }

  // ---------------------------
  // Dashboard / Smart Scan
  // ---------------------------
  Future<Map<String, dynamic>> smartScan() async {
    final res = await _ch.invokeMethod<Map>('smartScan');
    return res == null ? <String, dynamic>{} : Map<String, dynamic>.from(res);
  }

  // ---------------------------
  // Junk Cleanup
  // ---------------------------
  Future<List<Map<String, dynamic>>> scanJunk() async {
    final res = await _ch.invokeMethod<List>('scanJunk');
    return (res ?? [])
        .cast<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // ---------------------------
  // Large files
  // ---------------------------
  Future<List<Map<String, dynamic>>> scanLargeFiles({
    int topN = 100,
    String? root,
  }) async {
    final res = await _ch.invokeMethod<List>('scanLargeFiles', {
      'topN': topN,
      'root': root ?? '',
    });
    return (res ?? [])
        .cast<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // ---------------------------
  // Duplicates
  // ---------------------------
  Future<List<Map<String, dynamic>>> scanDuplicates({
    String? root,
    int minBytes = 1 * 1024 * 1024,
  }) async {
    final res = await _ch.invokeMethod<List>('scanDuplicates', {
      'root': root ?? '',
      'minBytes': minBytes,
    });
    return (res ?? [])
        .cast<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // ---------------------------
  // Uninstaller
  // ---------------------------
  Future<List<Map<String, dynamic>>> listInstalledApps() async {
    final res = await _ch.invokeMethod<List>('listInstalledApps');
    return (res ?? [])
        .cast<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<List<Map<String, dynamic>>> findAppLeftovers({
    required String bundleId,
    required String appName,
  }) async {
    final res = await _ch.invokeMethod<List>('findAppLeftovers', {
      'bundleId': bundleId,
      'appName': appName,
    });
    return (res ?? [])
        .cast<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  // ---------------------------
  // System actions
  // ---------------------------
  Future<int> moveToTrash(List<String> paths) async {
    final res = await _ch.invokeMethod<int>('moveToTrash', {'paths': paths});
    return res ?? 0;
  }

  Future<void> revealInFinder(String path) async {
    await _ch.invokeMethod<void>('revealInFinder', {'path': path});
  }

  Future<void> openPath(String path) async {
    await _ch.invokeMethod<void>('openPath', {'path': path});
  }
}
