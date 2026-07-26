import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import '../network/http_client.dart';
import '../storage/local_cache_manager.dart';

class SyncService extends ChangeNotifier {
  final LocalCacheManager _cache = LocalCacheManager();
  final HttpClient _http = HttpClient();
  StreamSubscription<ConnectivityResult>? _subscription;

  bool _isOnline = true;
  bool get isOnline => _isOnline;

  int _syncingCount = 0;
  int get pendingCount => _cache.pendingCount;
  int get syncingCount => _syncingCount;
  bool get isSyncing => _syncingCount > 0;

  void startMonitoring() {
    _subscription = Connectivity().onConnectivityChanged.listen((ConnectivityResult result) {
      final wasOffline = !_isOnline;
      _isOnline = result != ConnectivityResult.none;

      if (wasOffline && _isOnline && _cache.pendingCount > 0) {
        _processPendingOps();
      }

      notifyListeners();
    });
  }

  Future<void> _processPendingOps() async {
    final ops = _cache.getPendingOps();

    for (int i = 0; i < ops.length; i++) {
      final op = ops[i];
      final hiveKey = op['_hive_key'];
      final method = op['method'] as String;
      final path = op['path'] as String;
      final bodyStr = op['body'] as String?;
      Map<String, dynamic>? data;
      if (bodyStr != null && bodyStr.isNotEmpty) {
        try {
          data = jsonDecode(bodyStr) as Map<String, dynamic>;
        } catch (_) {}
      }

      _syncingCount = ops.length - i;
      notifyListeners();

      try {
        await _http.sendRaw(method, path, data: data);
        if (hiveKey != null) _cache.removePendingOp(hiveKey);
      } on SocketException {
        break;
      } on HttpException {
        if (hiveKey != null) _cache.removePendingOp(hiveKey);
      } catch (_) {
        if (hiveKey != null) _cache.removePendingOp(hiveKey);
      }
    }

    _syncingCount = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
