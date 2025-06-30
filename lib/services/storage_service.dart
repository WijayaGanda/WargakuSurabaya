import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/user_model.dart';
import '../utils/constants.dart';

class StorageService {
  static const String _tokenKey = AppConstants.tokenKey;
  static const String _isLoggedInKey = AppConstants.isLoggedInKey;
  static const String _userDataKey = AppConstants.userDataKey;

  // Save authentication token
  static Future<bool> saveToken(String token) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return await prefs.setString(_tokenKey, token);
    } catch (e) {
      return false;
    }
  }

  // Get authentication token
  static Future<String?> getToken() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getString(_tokenKey);
    } catch (e) {
      return null;
    }
  }

  // Remove authentication token
  static Future<bool> removeToken() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return await prefs.remove(_tokenKey);
    } catch (e) {
      return false;
    }
  }

  // Save login status
  static Future<bool> saveLoginStatus(bool isLoggedIn) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return await prefs.setBool(_isLoggedInKey, isLoggedIn);
    } catch (e) {
      return false;
    }
  }

  // Get login status
  static Future<bool> getLoginStatus() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_isLoggedInKey) ?? false;
    } catch (e) {
      return false;
    }
  }

  // Save user data
  static Future<bool> saveUserData(UserModel user) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String userJson = json.encode(user.toJson());
      return await prefs.setString(_userDataKey, userJson);
    } catch (e) {
      return false;
    }
  }

  // Get user data
  static Future<UserModel?> getUserData() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? userJson = prefs.getString(_userDataKey);
      if (userJson != null) {
        final Map<String, dynamic> userMap = json.decode(userJson);
        return UserModel.fromJson(userMap);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  // Clear all stored data (for logout)
  static Future<bool> clearAllData() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_isLoggedInKey);
      await prefs.remove(_userDataKey);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    try {
      final bool isLoggedIn = await getLoginStatus();
      final String? token = await getToken();
      return isLoggedIn && token != null && token.isNotEmpty;
    } catch (e) {
      return false;
    }
  }
}