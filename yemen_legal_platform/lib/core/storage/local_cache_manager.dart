import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

class LocalCacheManager {
  static final LocalCacheManager _instance = LocalCacheManager._internal();
  LocalCacheManager._internal();
  factory LocalCacheManager() => _instance;

  static const String _cacheBoxName = 'api_cache';
  static const String _opsBoxName = 'pending_ops';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_cacheBoxName);
    await Hive.openBox(_opsBoxName);
  }

  Box get _cache => Hive.box(_cacheBoxName);
  Box get _ops => Hive.box(_opsBoxName);

  String _cacheKey(String method, String path, Map<String, String>? queryParams) {
    final uri = '$method:$path';
    if (queryParams != null && queryParams.isNotEmpty) {
      final params = queryParams.entries.map((e) => '${e.key}=${e.value}').join('&');
      return '$uri?$params';
    }
    return uri;
  }

  void cacheApiResponse(String method, String path,
      {Map<String, String>? queryParams, required String responseBody}) {
    final key = _cacheKey(method, path, queryParams);
    _cache.put(key, responseBody);
  }

  String? getCachedApiResponse(String method, String path,
      {Map<String, String>? queryParams}) {
    final key = _cacheKey(method, path, queryParams);
    return _cache.get(key);
  }

  bool hasCachedResponse(String method, String path,
      {Map<String, String>? queryParams}) {
    final key = _cacheKey(method, path, queryParams);
    return _cache.containsKey(key);
  }

  void clearCache() => _cache.clear();

  void addPendingOp(String method, String path, {Map<String, dynamic>? data}) {
    final hiveKey = DateTime.now().millisecondsSinceEpoch.toString();
    _ops.put(hiveKey, {
      '_hive_key': hiveKey,
      'method': method,
      'path': path,
      'body': data != null ? jsonEncode(data) : null,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  List<Map> getPendingOps() {
    return _ops.values.cast<Map>().toList();
  }

  int get pendingCount => _ops.length;

  void removePendingOp(dynamic key) => _ops.delete(key);

  void clearPendingOps() => _ops.clear();
}
