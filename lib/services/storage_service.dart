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
      debugPrint('🧹 StorageService.clearAllData() called');
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_tokenMedcenKey);
      await prefs.remove(_userDataKey);
      await prefs.remove('login_username'); // Clear username for biometric
      await prefs.remove(_isLoggedInKey);
      await prefs.remove(_rememberLoginKey);
      debugPrint('🧹 All data cleared from storage');
      return true;
    } catch (e) {
      debugPrint('❌ Error clearing all data: $e');
      return false;
    }
  }

  // Clear data for manual logout (hapus semua termasuk biometric)
  static Future<bool> clearAllDataManualLogout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_tokenMedcenKey);
      await prefs.remove(_userDataKey);
      await prefs.remove('login_username');
      await prefs.remove('biometric_enabled');
      await prefs.remove('encrypted_credentials');
      await prefs.remove('biometric_user');
      await prefs.remove(_isLoggedInKey);
      await prefs.remove(_rememberLoginKey);
      await prefs.remove('recent_applications'); // Clear recent applications
      debugPrint('🧹 Manual logout - All data including biometric cleared');
      return true;
    } catch (e) {
      return false;
    }
  }

  // Clear data for auto logout (pertahankan biometric)
  static Future<bool> clearDataAutoLogout() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_tokenMedcenKey);
      await prefs.remove(_userDataKey);
      // TIDAK hapus login_username, biometric_enabled, encrypted_credentials
      await prefs.remove(_isLoggedInKey);
      await prefs.remove(_rememberLoginKey);
      debugPrint('⏰ Auto logout - Session data cleared, biometric preserved');
      return true;
    } catch (e) {
      return false;
    }
  }

  // Check if biometric data exists for quick re-login
  static Future<bool> hasBiometricDataForRelogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final hasUsername = prefs.getString('login_username') != null;
      final hasBiometric = prefs.getBool('biometric_enabled') ?? false;
      final hasCredentials = prefs.getString('encrypted_credentials') != null;

      debugPrint(
          '🔍 Biometric relogin check: username=$hasUsername, enabled=$hasBiometric, credentials=$hasCredentials');
      return hasUsername && hasBiometric && hasCredentials;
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

  // Simpan username untuk biometric
  static Future<void> saveUsername(String username) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('login_username', username);
      debugPrint('📝 Username saved for biometric: $username');
    } catch (e) {
      debugPrint('❌ Error saving username: $e');
    }
  }

  // Ambil username untuk biometric
  static Future<String?> getUsername() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final username = prefs.getString('login_username');
      debugPrint('📖 Username retrieved for biometric: $username');
      return username;
    } catch (e) {
      debugPrint('❌ Error getting username: $e');
      return null;
    }
  }

  // Save login state
  static Future<bool> saveLoginState(bool isLoggedIn) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_isLoggedInKey, isLoggedIn);
      if (isLoggedIn) {
        await prefs.setBool(_rememberLoginKey, true);
      }
      return true;
    } catch (e) {
      return false;
    }
  }

  // Save temporary password
  static Future<bool> saveTempPassword(String password) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tempPasswordKey, password);
      return true;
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
      debugPrint('❌ Error getting temp password: $e');
      return null;
    }
  }

  // Remove temporary password
  static Future<bool> removeTempPassword() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tempPasswordKey);
      return true;
    } catch (e) {
      debugPrint('❌ Error removing temp password: $e');
      return false;
    }
  }

  // Check if user is authenticated (token exists and persistent login enabled)
  static Future<bool> isAuthenticated() async {
    try {
      final String? token = await getToken();
      final prefs = await SharedPreferences.getInstance();
      final bool isLoggedIn = prefs.getBool(_isLoggedInKey) ?? false;

      debugPrint('🔍 === StorageService.isAuthenticated() ===');
      debugPrint('🔍 Token exists: ${token != null}');
      debugPrint(
          '🔍 Token value: ${token != null ? "${token.substring(0, 20)}..." : "NULL"}');
      debugPrint('🔍 IsLoggedIn flag: $isLoggedIn');
      debugPrint('🔍 Final result: ${token != null && isLoggedIn}');
      debugPrint('🔍 =======================================');

      return token != null && isLoggedIn;
    } catch (e) {
      debugPrint('❌ Error checking authentication: $e');
      return false;
    }
  }
}
