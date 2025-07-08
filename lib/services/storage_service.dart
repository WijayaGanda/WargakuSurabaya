import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class StorageService {
  static const String _tokenKey = AppConstants.tokenKey;
  static const String _tokenMedcenKey = AppConstants.tokenMedcenKey;
  static const String _userDataKey = AppConstants.userDataKey;
  static const String _isLoggedInKey = AppConstants.isLoggedInKey;
  static const String _lastLoginTimeKey = AppConstants.lastLoginTimeKey;
  static const String _rememberLoginKey = AppConstants.rememberLoginKey;
  static const String _tempPasswordKey = 'temp_password';

  // Save authentication token
  static Future<bool> saveToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(_tokenKey, token);
    } catch (e) {
      return false;
    }
  }

  // Get authentication token
  static Future<String?> getToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    } catch (e) {
      return null;
    }
  }

  // Remove authentication token
  static Future<bool> removeToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_tokenKey);
    } catch (e) {
      return false;
    }
  }

  // Save tokenMedcen
  static Future<bool> saveTokenMedcen(String tokenMedcen) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(_tokenMedcenKey, tokenMedcen);
    } catch (e) {
      return false;
    }
  }

  // Get tokenMedcen
  static Future<String?> getTokenMedcen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenMedcenKey);
    } catch (e) {
      return null;
    }
  }

  // Remove tokenMedcen
  static Future<bool> removeTokenMedcen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_tokenMedcenKey);
    } catch (e) {
      return false;
    }
  }

  // Save user data
  static Future<bool> saveUserData(UserModel user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String userJson = json.encode(user.toJson());

      debugPrint('💾 StorageService.saveUserData()');
      debugPrint('  - Username: ${user.username}');
      debugPrint('  - Name: ${user.nama}');
      debugPrint('  - JSON: $userJson');

      return await prefs.setString(_userDataKey, userJson);
    } catch (e) {
      debugPrint('❌ StorageService.saveUserData() error: $e');
      return false;
    }
  }

  // Get user data
  static Future<UserModel?> getUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? userJson = prefs.getString(_userDataKey);

      debugPrint('📖 StorageService.getUserData()');
      debugPrint('  - JSON found: ${userJson != null}');

      if (userJson != null) {
        debugPrint('  - JSON content: $userJson');
        final Map<String, dynamic> userMap = json.decode(userJson);
        final user = UserModel.fromJson(userMap);

        debugPrint('  - Restored username: ${user.username}');
        debugPrint('  - Restored name: ${user.nama}');

        return user;
      }
      return null;
    } catch (e) {
      debugPrint('❌ StorageService.getUserData() error: $e');
      return null;
    }
  }

  // Remove user data
  static Future<bool> removeUserData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_userDataKey);
    } catch (e) {
      return false;
    }
  }

  // Clear all stored data (for logout)
  static Future<bool> clearAllData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_tokenMedcenKey);
      await prefs.remove(_userDataKey);
      await clearLoginState();
      return true;
    } catch (e) {
      return false;
    }
  }

  // Check if user is authenticated (token exists and persistent login enabled)
  static Future<bool> isAuthenticated() async {
    try {
      final String? token = await getToken();
      final bool persistentLogin = await getPersistentLoginState();

      debugPrint('🔍 StorageService.isAuthenticated()');
      debugPrint('  - Token exists: ${token != null && token.isNotEmpty}');
      debugPrint('  - Persistent login: $persistentLogin');
      debugPrint(
          '  - Final result: ${token != null && token.isNotEmpty && persistentLogin}');

      return token != null && token.isNotEmpty && persistentLogin;
    } catch (e) {
      debugPrint('❌ StorageService.isAuthenticated() error: $e');
      return false;
    }
  }

  // Save login state persistently
  static Future<bool> saveLoginState(bool isLoggedIn) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, isLoggedIn);
      if (isLoggedIn) {
        await prefs.setInt(
            _lastLoginTimeKey, DateTime.now().millisecondsSinceEpoch);
        await prefs.setBool(_rememberLoginKey, true);
      }

      debugPrint('💾 StorageService.saveLoginState($isLoggedIn)');
      debugPrint('  - isLoggedIn saved: $isLoggedIn');
      debugPrint('  - rememberLogin saved: $isLoggedIn');

      return true;
    } catch (e) {
      debugPrint('❌ StorageService.saveLoginState() error: $e');
      return false;
    }
  }

  // Get persistent login state
  static Future<bool> getPersistentLoginState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bool isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;
      final bool rememberLogin = prefs.getBool(_rememberLoginKey) ?? false;

      debugPrint('📖 StorageService.getPersistentLoginState()');
      debugPrint('  - isLoggedIn: $isLoggedIn');
      debugPrint('  - rememberLogin: $rememberLogin');
      debugPrint('  - Result: ${isLoggedIn && rememberLogin}');

      return isLoggedIn && rememberLogin;
    } catch (e) {
      debugPrint('❌ StorageService.getPersistentLoginState() error: $e');
      return false;
    }
  }

  // Clear login state
  static Future<bool> clearLoginState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_isLoggedInKey);
      await prefs.remove(_lastLoginTimeKey);
      await prefs.remove(_rememberLoginKey);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Save temporary password (for update profile)
  static Future<bool> saveTempPassword(String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setString(_tempPasswordKey, password);
    } catch (e) {
      return false;
    }
  }

  // Get temporary password
  static Future<String?> getTempPassword() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tempPasswordKey);
    } catch (e) {
      return null;
    }
  }

  // Remove temporary password
  static Future<bool> removeTempPassword() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_tempPasswordKey);
    } catch (e) {
      return false;
    }
  }

  // Debug method to check all stored data
  static Future<void> debugPrintAllStoredData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      debugPrint('🗃️  === ALL STORED DATA ===');
      debugPrint('Token: ${prefs.getString(_tokenKey)}');
      debugPrint('TokenMedcen: ${prefs.getString(_tokenMedcenKey)}');
      debugPrint('UserData: ${prefs.getString(_userDataKey)}');
      debugPrint('IsLoggedIn: ${prefs.getBool(_isLoggedInKey)}');
      debugPrint('RememberLogin: ${prefs.getBool(_rememberLoginKey)}');
      debugPrint('LastLoginTime: ${prefs.getInt(_lastLoginTimeKey)}');
      debugPrint('TempPassword: ${prefs.getString(_tempPasswordKey)}');
      debugPrint('========================');
    } catch (e) {
      debugPrint('❌ Error reading stored data: $e');
    }
  }
}
