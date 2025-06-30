import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  bool _isLoading = false;
  bool _isLoggedIn = false;
  UserModel? _user;
  String? _token;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  UserModel? get user => _user;
  String? get token => _token;
  String? get errorMessage => _errorMessage;

  // Initialize auth state from storage
  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      _isLoggedIn = await StorageService.isAuthenticated();
      if (_isLoggedIn) {
        _token = await StorageService.getToken();
        _user = await StorageService.getUserData();
      }
    } catch (e) {
      _isLoggedIn = false;
      _token = null;
      _user = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Login function
  Future<bool> login(String nikOrEmail, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final Map<String, dynamic> response = await _apiService.login(nikOrEmail, password);
      
      if (response['success'] == true) {
        _token = response['token'];
        _user = UserModel.fromJson(response['user']);
        _isLoggedIn = true;
        
        // Save to storage
        await StorageService.saveToken(_token!);
        await StorageService.saveLoginStatus(true);
        await StorageService.saveUserData(_user!);
        
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Login failed';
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

  // Logout function
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Clear storage
      await StorageService.clearAllData();
      
      // Clear state
      _isLoggedIn = false;
      _token = null;
      _user = null;
      _errorMessage = null;
    } catch (e) {
      // Even if clearing fails, force logout
      _isLoggedIn = false;
      _token = null;
      _user = null;
      _errorMessage = null;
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
      final bool success = await _apiService.updateUserProfile(_token!, userData);
      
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

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}