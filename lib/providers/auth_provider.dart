import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  bool _isLoggedIn = false;
  UserModel? _user;
  String? _token;
  String? _tokenMedcen;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  UserModel? get user => _user;
  String? get token => _token;
  String? get tokenMedcen => _tokenMedcen;
  set token(String? value) {
    _token = value;
    notifyListeners();
  }

  String? get errorMessage => _errorMessage;
  set errorMessage(String? value) {
    _errorMessage = value;
    notifyListeners();
  }

  // Initialize auth state from storage
  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Cek persistent login state
      _isLoggedIn = await StorageService.isAuthenticated();
      if (_isLoggedIn) {
        _token = await StorageService.getToken();
        _tokenMedcen = await StorageService.getTokenMedcen();
        _user = await StorageService.getUserData();

        // Jika token atau user data tidak ada, reset status login
        if (_token == null || _user == null) {
          _isLoggedIn = false;
          _token = null;
          _tokenMedcen = null;
          _user = null;
          await StorageService.clearAllData();
        }
      }
    } catch (e) {
      _isLoggedIn = false;
      _token = null;
      _tokenMedcen = null;
      _user = null;
      // Jika terjadi error, bersihkan semua data untuk mencegah inkonsistensi
      await StorageService.clearAllData();
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('https://wargaku.surabaya.go.id/api/v1/auth/login'),
        body: {
          'username': username,
          'password': password,
        },
      );

      final data = jsonDecode(response.body);

      final accessToken = data['data']?['access_token'];
      final tokenMedcen = data['tokenMedcen'];
      // Ambil userData dari response, jika tidak ada buat map minimal username
      final userData = data['data']?['user'] ?? {'username': username};

      if (data['status'] == true && accessToken != null) {
        _token = accessToken;
        _tokenMedcen = tokenMedcen;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('access_token', _token!);

        // Simpan tokenMedcen jika ada
        if (_tokenMedcen != null) {
          await StorageService.saveTokenMedcen(_tokenMedcen!);
        }

        // Selalu simpan user, walau hanya username
        _user = UserModel.fromJson({
          'username': userData['username'] ?? username,
          'nama': userData['nama'] ?? userData['name'] ?? '',
          'email': userData['email'] ?? '',
          'nomorTelepon': userData['nomorTelepon'] ??
              userData['noTelp'] ??
              userData['phone'] ??
              '',
          'nik': userData['nik'] ?? '', // NIK tetap diisi kosong jika tidak ada
        });
        await StorageService.saveUserData(_user!);

        // Simpan status login persisten
        await StorageService.saveLoginState(true);

        _errorMessage = null;
        _isLoading = false;
        _isLoggedIn = true;

        debugPrint('Login successful for user: ${_user!.username}');
        debugPrint('Token saved: ${_token != null}');
        debugPrint('TokenMedcen saved: ${_tokenMedcen != null}');

        notifyListeners();
        return true;
      } else {
        _errorMessage = data['message'] ?? 'Login gagal';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan jaringan';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout function
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Clear storage terlebih dahulu
      await StorageService.clearAllData();

      // Clear state
      _isLoggedIn = false;
      _token = null;
      _tokenMedcen = null;
      _user = null;
      _errorMessage = null;

      debugPrint('User logged out successfully');
    } catch (e) {
      // Even if clearing fails, force logout
      _isLoggedIn = false;
      _token = null;
      _tokenMedcen = null;
      _user = null;
      _errorMessage = null;

      debugPrint('Logout error: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Update user profile
  Future<bool> updateProfile(Map<String, dynamic> userData) async {
    if (!_isLoggedIn || _token == null) return false;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final bool success =
          await _apiService.updateUserProfile(_token!, userData);

      if (success) {
        // Update local user data
        final updatedUserData = Map<String, dynamic>.from(_user!.toJson());
        updatedUserData.addAll(userData);
        _user = UserModel.fromJson(updatedUserData);

        // Save to storage
        await StorageService.saveUserData(_user!);

        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Failed to update profile';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Method untuk force refresh authentication state
  Future<void> refreshAuthState() async {
    await initializeAuth();
  }

  // Method untuk mengecek apakah user masih valid
  bool get hasValidSession {
    return _isLoggedIn && _token != null && _user != null;
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
