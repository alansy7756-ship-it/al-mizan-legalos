import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../core/network/http_client.dart';
import '../../core/storage/secure_storage.dart';

enum AuthStatus {
  uninitialized,
  unauthenticated,
  authenticated,
  firmRequired,
  loading,
}

class AuthProvider extends ChangeNotifier {
  final SecureStorageService _storage = SecureStorageService();
  final HttpClient _http = HttpClient();

  AuthStatus _status = AuthStatus.uninitialized;
  Map<String, dynamic>? _user;
  Map<String, dynamic>? _currentFirm;
  List<Map<String, dynamic>> _userFirms = [];
  String? _error;

  AuthProvider() {
    _tryAutoLogin();
  }

  AuthStatus get status => _status;
  Map<String, dynamic>? get user => _user;
  Map<String, dynamic>? get currentFirm => _currentFirm;
  List<Map<String, dynamic>> get userFirms => _userFirms;
  String? get error => _error;

  Future<void> _tryAutoLogin() async {
    try {
      final token = await _storage.getAccessToken();
      if (token != null) {
        final userJson = await _storage.getUser();
        final firmJson = await _storage.getFirm();
        if (userJson != null) {
          _user = _simpleParse(userJson);
          _status =
              firmJson != null ? AuthStatus.authenticated : AuthStatus.firmRequired;
          _currentFirm = firmJson != null ? _simpleParse(firmJson) : null;
          if (_currentFirm != null) {
            _userFirms = [_currentFirm!];
          }
          notifyListeners();
          return;
        }
      }
    } catch (_) {
    }
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final data = await _http.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
        skipAuth: true,
      );

      final accessToken = data['access'] as String;
      final refreshToken = data['refresh'] as String?;

      await _storage.saveAccessToken(accessToken);
      if (refreshToken != null) {
        await _storage.saveRefreshToken(refreshToken);
      }

      if (data['user'] != null) {
        _user = data['user'] as Map<String, dynamic>;
        await _storage.saveUser(jsonEncode(_user));
      }

      final role = _user?['role'] as String?;

      if (data['firms'] != null) {
        _userFirms = (data['firms'] as List).cast<Map<String, dynamic>>();
        if (_userFirms.length == 1) {
          _currentFirm = _userFirms.first;
          await _storage.saveFirm(jsonEncode(_currentFirm));
          _status = AuthStatus.authenticated;
        } else if (_userFirms.length > 1) {
          _status = AuthStatus.firmRequired;
        } else {
          // If userFirms is empty, auto-authenticate if engineer/client or default
          _status = AuthStatus.authenticated;
        }
      } else {
        _status = AuthStatus.authenticated;
      }

      if (role == 'engineer' || role == 'client') {
        _status = AuthStatus.authenticated;
      }

      notifyListeners();
      return true;
    } on HttpException catch (e) {
      _error = e.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (e) {
      _error = ErrorMessages.networkError;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(Map<String, dynamic> userData) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final data = await _http.post(ApiEndpoints.register, data: userData);

      final accessToken = data['access'] as String;
      await _storage.saveAccessToken(accessToken);

      if (data['user'] != null) {
        _user = data['user'] as Map<String, dynamic>;
        await _storage.saveUser(jsonEncode(_user));
      }

      _status = AuthStatus.firmRequired;
      notifyListeners();
      return true;
    } on HttpException catch (e) {
      _error = e.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (e) {
      _error = ErrorMessages.networkError;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  void selectFirm(Map<String, dynamic> firm) {
    _currentFirm = firm;
    _storage.saveFirm(jsonEncode(firm));
    _status = AuthStatus.authenticated;
    notifyListeners();
  }

  void activateCurrentFirm(Map<String, dynamic> updatedFirm) {
    _currentFirm = updatedFirm;
    _storage.saveFirm(jsonEncode(updatedFirm));
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken != null) {
        await _http.post(ApiEndpoints.logout, data: {'refresh': refreshToken});
      }
    } catch (_) {}
    await _storage.clearAll();
    _user = null;
    _currentFirm = null;
    _userFirms = [];
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> clientLogin(String phone, String password) async {
    _status = AuthStatus.loading;
    _error = null;
    notifyListeners();

    try {
      final data = await _http.post(
        ApiEndpoints.clientLogin,
        data: {'phone': phone, 'password': password},
        skipAuth: true,
      );

      final accessToken = data['access'] as String;
      await _storage.saveAccessToken(accessToken);

      if (data['user'] != null) {
        _user = data['user'] as Map<String, dynamic>;
        await _storage.saveUser(jsonEncode(_user));
      }

      if (data['client'] != null) {
        _currentFirm = data['client'] as Map<String, dynamic>;
        await _storage.saveFirm(jsonEncode(_currentFirm));
        _userFirms = [_currentFirm!];
      }

      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on HttpException catch (e) {
      _error = e.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    } catch (e) {
      _error = ErrorMessages.networkError;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Map<String, dynamic> _simpleParse(String json) {
    return jsonDecode(json) as Map<String, dynamic>;
  }
}
