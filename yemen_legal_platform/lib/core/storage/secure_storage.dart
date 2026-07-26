import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

class SecureStorageService {
  static final SecureStorageService _instance = SecureStorageService._internal();

  SecureStorageService._internal();

  factory SecureStorageService() => _instance;

  Future<void> saveAccessToken(String token) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyAccessToken, token);
    } else {
      await const FlutterSecureStorage().write(key: AppConstants.keyAccessToken, value: token);
    }
  }

  Future<String?> getAccessToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(AppConstants.keyAccessToken);
    }
    return await const FlutterSecureStorage().read(key: AppConstants.keyAccessToken);
  }

  Future<void> saveRefreshToken(String token) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyRefreshToken, token);
    } else {
      await const FlutterSecureStorage().write(key: AppConstants.keyRefreshToken, value: token);
    }
  }

  Future<String?> getRefreshToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(AppConstants.keyRefreshToken);
    }
    return await const FlutterSecureStorage().read(key: AppConstants.keyRefreshToken);
  }

  Future<void> saveUser(String userJson) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyUser, userJson);
    } else {
      await const FlutterSecureStorage().write(key: AppConstants.keyUser, value: userJson);
    }
  }

  Future<String?> getUser() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(AppConstants.keyUser);
    }
    return await const FlutterSecureStorage().read(key: AppConstants.keyUser);
  }

  Future<void> saveFirm(String firmJson) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(AppConstants.keyFirm, firmJson);
    } else {
      await const FlutterSecureStorage().write(key: AppConstants.keyFirm, value: firmJson);
    }
  }

  Future<String?> getFirm() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(AppConstants.keyFirm);
    }
    return await const FlutterSecureStorage().read(key: AppConstants.keyFirm);
  }

  Future<void> deleteAccessToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.keyAccessToken);
    } else {
      await const FlutterSecureStorage().delete(key: AppConstants.keyAccessToken);
    }
  }

  Future<void> deleteRefreshToken() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.keyRefreshToken);
    } else {
      await const FlutterSecureStorage().delete(key: AppConstants.keyRefreshToken);
    }
  }

  Future<void> clearAll() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppConstants.keyAccessToken);
      await prefs.remove(AppConstants.keyRefreshToken);
      await prefs.remove(AppConstants.keyUser);
      await prefs.remove(AppConstants.keyFirm);
    } else {
      const storage = FlutterSecureStorage();
      await storage.delete(key: AppConstants.keyAccessToken);
      await storage.delete(key: AppConstants.keyRefreshToken);
      await storage.delete(key: AppConstants.keyUser);
      await storage.delete(key: AppConstants.keyFirm);
    }
  }
}
