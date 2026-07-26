import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/app_constants.dart';
import '../storage/local_cache_manager.dart';
import '../storage/secure_storage.dart';

class HttpClient {
  static final HttpClient _instance = HttpClient._internal();
  static final SecureStorageService _storage = SecureStorageService();
  final LocalCacheManager _cache = LocalCacheManager();

  HttpClient._internal();

  factory HttpClient() => _instance;

  Future<Map<String, String>> _getHeaders({bool skipAuth = false}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (!skipAuth) {
      final token = await _storage.getAccessToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Uri _buildUri(String path, {Map<String, String>? queryParams}) {
    final baseUrl = AppConstants.apiBaseUrl;
    // Ensure clean joining of base url and path
    final cleanPath = path.startsWith('/') ? path : '/$path';
    final uriStr = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) + cleanPath : '$baseUrl$cleanPath';
    final uri = Uri.parse(uriStr);
    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(queryParameters: queryParams);
    }
    return uri;
  }

  void _logRequest(String method, Uri uri, Map<String, String> headers, String? body) {
    developer.log('🌐 HTTP REQUEST: [$method] $uri', name: 'HttpClient');
    final safeHeaders = Map<String, String>.from(headers);
    if (safeHeaders.containsKey('Authorization')) {
      safeHeaders['Authorization'] = 'Bearer [MASKED]';
    }
    developer.log('Headers: $safeHeaders', name: 'HttpClient');
    if (body != null && body.isNotEmpty) {
      String safeBody = body;
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map) {
          final maskedMap = Map<String, dynamic>.from(decoded);
          if (maskedMap.containsKey('password')) maskedMap['password'] = '******';
          if (maskedMap.containsKey('refresh')) maskedMap['refresh'] = '******';
          if (maskedMap.containsKey('access')) maskedMap['access'] = '******';
          safeBody = jsonEncode(maskedMap);
        }
      } catch (_) {}
      developer.log('Body: $safeBody', name: 'HttpClient');
    }
  }

  void _logResponse(int statusCode, String uri, String body, Duration duration) {
    developer.log('📥 HTTP RESPONSE: [$statusCode] $uri (${duration.inMilliseconds}ms)', name: 'HttpClient');
    if (body.isNotEmpty) {
      String safeBody = body;
      try {
        final decoded = jsonDecode(body);
        if (decoded is Map) {
          final maskedMap = Map<String, dynamic>.from(decoded);
          if (maskedMap.containsKey('access')) maskedMap['access'] = '******';
          if (maskedMap.containsKey('refresh')) maskedMap['refresh'] = '******';
          if (maskedMap.containsKey('token')) maskedMap['token'] = '******';
          safeBody = jsonEncode(maskedMap);
        }
      } catch (_) {}
      developer.log('Response Body: ${safeBody.length > 500 ? safeBody.substring(0, 500) + '...' : safeBody}', name: 'HttpClient');
    }
  }

  Future<Map<String, dynamic>> _refreshAccessToken() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      throw HttpException('لا يوجد رمز تحديث، الرجاء تسجيل الدخول مجدداً', 401);
    }
    final uri = _buildUri(ApiEndpoints.refresh);
    final headers = {'Content-Type': 'application/json', 'Accept': 'application/json'};
    final body = jsonEncode({'refresh': refreshToken});

    _logRequest('POST', uri, headers, body);
    final stopwatch = Stopwatch()..start();

    try {
      final response = await http
          .post(uri, headers: headers, body: body)
          .timeout(const Duration(seconds: AppConstants.connectionTimeout));
      stopwatch.stop();
      _logResponse(response.statusCode, uri.toString(), response.body, stopwatch.elapsed);

      if (response.statusCode != 200) {
        await _storage.deleteAccessToken();
        await _storage.deleteRefreshToken();
        throw HttpException('انتهت الجلسة، الرجاء تسجيل الدخول مجدداً', 401);
      }
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final newAccess = data['access'] as String;
      await _storage.saveAccessToken(newAccess);
      if (data['refresh'] != null) {
        await _storage.saveRefreshToken(data['refresh'] as String);
      }
      return data;
    } on SocketException catch (_) {
      throw HttpException('Network Unreachable: تعذر الاتصال بالخادم. تحقق من اتصال الإنترنت أو عنوان الخادم.', 0);
    } on TimeoutException catch (_) {
      throw HttpException('Network Timeout: انانتهت مهلة الاتصال بالخادم.', 408);
    } on HandshakeException catch (_) {
      throw HttpException('SSL/Certificate Error: خطأ في شهادة الأمان أو الاتصال المشفر (SSL/CORS).', 495);
    }
  }

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Map<String, dynamic>? data,
    Map<String, String>? queryParams,
    bool skipAuth = false,
    bool skipOffline = false,
  }) async {
    http.Response response;
    final uri = _buildUri(path, queryParams: queryParams);
    final headers = await _getHeaders(skipAuth: skipAuth);
    final body = data != null ? jsonEncode(data) : null;

    _logRequest(method, uri, headers, body);
    final stopwatch = Stopwatch()..start();

    try {
      switch (method) {
        case 'GET':
          response = await http.get(uri, headers: headers);
        case 'POST':
          response = await http.post(uri, headers: headers, body: body);
        case 'PUT':
          response = await http.put(uri, headers: headers, body: body);
        case 'PATCH':
          response = await http.patch(uri, headers: headers, body: body);
        case 'DELETE':
          response = await http.delete(uri, headers: headers);
        default:
          throw ArgumentError('Unsupported HTTP method: $method');
      }

      stopwatch.stop();
      _logResponse(response.statusCode, uri.toString(), response.body, stopwatch.elapsed);

      if (response.statusCode == 401 && !skipAuth) {
        try {
          await _refreshAccessToken();
        } on HttpException {
          rethrow;
        }
        final newHeaders = await _getHeaders(skipAuth: skipAuth);
        final retryWatch = Stopwatch()..start();
        switch (method) {
          case 'GET':
            response = await http.get(uri, headers: newHeaders);
          case 'POST':
            response = await http.post(uri, headers: newHeaders, body: body);
          case 'PUT':
            response = await http.put(uri, headers: newHeaders, body: body);
          case 'PATCH':
            response = await http.patch(uri, headers: newHeaders, body: body);
          case 'DELETE':
            response = await http.delete(uri, headers: newHeaders);
        }
        retryWatch.stop();
        _logResponse(response.statusCode, '${uri.toString()} (retry)', response.body, retryWatch.elapsed);
      }

      if (method == 'GET') {
        _cache.cacheApiResponse(method, path,
            queryParams: queryParams, responseBody: response.body);
      }

      return _handleResponse(response);
    } on SocketException catch (_) {
      if (skipOffline) throw HttpException('Network Unreachable: لا يوجد اتصال بالإنترنت أو الخادم غير متصل.', 0);
      return _handleOffline(method, path, data: data, queryParams: queryParams);
    } on TimeoutException catch (_) {
      if (skipOffline) throw HttpException('Network Timeout: انتهت مهلة الاتصال بالخادم.', 408);
      return _handleOffline(method, path, data: data, queryParams: queryParams);
    } on HandshakeException catch (_) {
      throw HttpException('SSL/CORS Error: خطأ في شهادة الأمان أو رفض الاتصال من الخادم (SSL/CORS).', 495);
    } on HttpException {
      rethrow;
    } catch (e) {
      throw HttpException('خطأ غير متوقع في الاتصال: $e', 500);
    }
  }

  Future<Map<String, dynamic>> _handleOffline(
    String method,
    String path, {
    Map<String, dynamic>? data,
    Map<String, String>? queryParams,
  }) async {
    if (method == 'GET') {
      final cached = _cache.getCachedApiResponse(method, path, queryParams: queryParams);
      if (cached != null) {
        return jsonDecode(cached) as Map<String, dynamic>;
      }
      throw HttpException('Network Unreachable: لا يمكن الوصول للخادم حالياً.', 0);
    }

    _cache.addPendingOp(method, path, data: data);
    return {'offline': true, 'queued': true, 'pending': _cache.pendingCount};
  }

  Future<Map<String, dynamic>> sendRaw(
    String method,
    String path, {
    Map<String, dynamic>? data,
  }) async {
    return _send(method, path, data: data, skipOffline: true, skipAuth: true);
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? queryParams,
    bool skipAuth = false,
  }) =>
      _send('GET', path, queryParams: queryParams, skipAuth: skipAuth).timeout(
        const Duration(seconds: AppConstants.connectionTimeout),
      );

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    bool skipAuth = false,
  }) =>
      _send('POST', path, data: data, skipAuth: skipAuth).timeout(
        const Duration(seconds: AppConstants.connectionTimeout),
      );

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? data,
  }) =>
      _send('PUT', path, data: data).timeout(
        const Duration(seconds: AppConstants.connectionTimeout),
      );

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? data,
  }) =>
      _send('PATCH', path, data: data).timeout(
        const Duration(seconds: AppConstants.connectionTimeout),
      );

  Future<Map<String, dynamic>> delete(String path) => _send('DELETE', path).timeout(
        const Duration(seconds: AppConstants.connectionTimeout),
      );

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      try {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } catch (_) {
        return {'raw': response.body};
      }
    }

    String message;
    try {
      final body = jsonDecode(response.body);
      if (body is Map && body.containsKey('detail')) {
        message = body['detail'].toString();
      } else if (body is Map && body.containsKey('error')) {
        message = body['error'].toString();
      } else if (body is Map && body.containsKey('message')) {
        message = body['message'].toString();
      } else {
        message = _extractFirstError(body);
      }
    } catch (_) {
      message = response.body.isNotEmpty ? response.body : 'خطأ في الخادم (${response.statusCode})';
    }

    // Enhance status code messages
    if (response.statusCode == 401) {
      message = message.contains('غير صحيحة') || message.contains('Invalid') 
          ? 'بيانات الدخول غير صحيحة (اسم المستخدم أو كلمة المرور خاطئة).' 
          : 'غير مصرح (401): $message';
    } else if (response.statusCode == 403) {
      message = 'ممنوع الوصول (403): ليس لديك الصلاحية الكافية.';
    } else if (response.statusCode == 404) {
      message = 'المورد غير موجود (404).';
    } else if (response.statusCode >= 500) {
      message = 'خطأ داخلي في الخادم (${response.statusCode}): يرجى المحاولة لاحقاً.';
    }

    throw HttpException(message, response.statusCode);
  }

  String _extractFirstError(dynamic body) {
    if (body is Map) {
      for (final key in body.keys) {
        final value = body[key];
        if (value is List && value.isNotEmpty) return '$key: ${value.first}';
        return '$key: $value';
      }
    }
    return ErrorMessages.unknownError;
  }

  Future<http.Response> downloadFile(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    var response = await http
        .get(
          _buildUri(path, queryParams: queryParams),
          headers: await _getHeaders(),
        )
        .timeout(const Duration(seconds: 60));
    if (response.statusCode == 401) {
      try {
        await _refreshAccessToken();
      } on HttpException {
        rethrow;
      }
      response = await http
          .get(
            _buildUri(path, queryParams: queryParams),
            headers: await _getHeaders(),
          )
          .timeout(const Duration(seconds: 60));
    }
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response;
    }
    throw HttpException('فشل التحميل: ${response.statusCode}', response.statusCode);
  }

  Future<Map<String, dynamic>> uploadFile(
    String path, {
    required File file,
    Map<String, String>? fields,
    void Function(int sent, int total)? onProgress,
  }) async {
    final uri = _buildUri(path);
    final request = http.MultipartRequest('POST', uri);
    final headers = await _getHeaders();
    request.headers.addAll(headers);
    request.headers.remove('Content-Type');
    request.files.add(await http.MultipartFile.fromPath('file', file.path));
    if (fields != null) {
      request.fields.addAll(fields);
    }
    final streamed = await request.send().timeout(const Duration(seconds: 120));
    final response = await http.Response.fromStream(streamed);
    return _handleResponse(response);
  }

  Future<void> setToken(String token) async {
    await _storage.saveAccessToken(token);
  }

  Future<void> clearToken() async {
    await _storage.deleteAccessToken();
  }
}

class HttpException implements Exception {
  final String message;
  final int statusCode;

  HttpException(this.message, this.statusCode);

  @override
  String toString() => message;
}
