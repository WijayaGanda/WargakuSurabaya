import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wargakuv3/utils/constants.dart';
import '../models/user_model.dart';
import '../models/login_response_model.dart';
import '../models/user_response_model.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../services/auto_logout_service.dart';
import '../services/biometric_service.dart';
import '../services/saved_accounts_service.dart';
import 'package:http/http.dart' as http;

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final BiometricService _biometricService = BiometricService();

  bool _isLoading = false;
  bool _isLoggedIn = false;
  UserModel? _user;
  String? _token;
  String? _tokenMedcen;
  String? _redirectUrl;
  String? get redirectUrl => _redirectUrl;
  String? _errorMessage;
  int? _uidMedcen;
  int? _instansiIdMedcen;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  UserModel? get user => _user;
  String? get token => _token;
  String? get tokenMedcen => _tokenMedcen;
  int? get uidMedcen => _uidMedcen;
  int? get instansiIdMedcen => _instansiIdMedcen;

  // Helper method to check chat permissions
  bool canAccessChat(int? keluhanUserId, int? keluhanInstansiId) {
    debugPrint('🔍 === CHAT PERMISSION CHECK ===');
    debugPrint('🔍 Input parameters:');
    debugPrint('   - keluhanUserId: $keluhanUserId');
    debugPrint('   - keluhanInstansiId: $keluhanInstansiId');
    debugPrint('🔍 AuthProvider state:');
    debugPrint('   - isLoggedIn: $_isLoggedIn');
    debugPrint('   - user: ${_user?.toJson()}');
    debugPrint('   - uidMedcen: $_uidMedcen');
    debugPrint('   - instansiIdMedcen: $_instansiIdMedcen');

    // User must be logged in
    if (!_isLoggedIn || _user == null) {
      debugPrint('❌ Chat access denied: User not logged in');
      return false;
    }

    // Special case: if is_kec_kel is null, user can always chat (no restrictions)
    if (_user!.isKecKel == null) {
      debugPrint(
          '✅ Chat access granted: is_kec_kel is null - no restrictions apply');
      return true;
    }

    // For users with is_kec_kel not null, apply additional checks:
    // Either uid_medcen matches keluhan user_id OR instansi_id_medcen matches keluhan instansi_id
    bool uidMatches = _uidMedcen != null && _uidMedcen == keluhanUserId;
    bool instansiMatches =
        _instansiIdMedcen != null && _instansiIdMedcen == keluhanInstansiId;

    if (!uidMatches && !instansiMatches) {
      debugPrint(
          '❌ Chat access denied: Neither uid_medcen nor instansi_id_medcen matches');
      debugPrint(
          '   - uid_medcen ($_uidMedcen) vs keluhan user_id ($keluhanUserId): ${uidMatches ? "✅" : "❌"}');
      debugPrint(
          '   - instansi_id_medcen ($_instansiIdMedcen) vs keluhan instansi_id ($keluhanInstansiId): ${instansiMatches ? "✅" : "❌"}');
      return false;
    }

    debugPrint(
        '✅ Chat access granted: At least one criteria matched for user with is_kec_kel');
    debugPrint('   - User logged in: $_isLoggedIn');
    debugPrint('   - is_kec_kel: ${_user!.isKecKel}');
    debugPrint(
        '   - uid_medcen match: ${uidMatches ? "✅ $_uidMedcen == $keluhanUserId" : "❌ $_uidMedcen != $keluhanUserId"}');
    debugPrint(
        '   - instansi_id_medcen match: ${instansiMatches ? "✅ $_instansiIdMedcen == $keluhanInstansiId" : "❌ $_instansiIdMedcen != $keluhanInstansiId"}');

    return true;
  }

  set token(String? value) {
    _token = value;
    notifyListeners();
  }

  String? get errorMessage => _errorMessage;
  set errorMessage(String? value) {
    _errorMessage = value;
    notifyListeners();
  }

  // Method to reset loading state
  void resetLoadingState() {
    _isLoading = false;
    notifyListeners();
    debugPrint('🔄 Loading state reset');
  }

  // Initialize auth state from storage
  Future<void> initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      debugPrint('🔍 === AUTH INITIALIZATION START ===');

      // Clean up any duplicate remembered accounts first
      await SavedAccountsService.cleanupRememberedAccounts();

      // Cek persistent login state
      _isLoggedIn = await StorageService.isAuthenticated();
      debugPrint('🔍 isAuthenticated from storage: $_isLoggedIn');

      if (_isLoggedIn) {
        _token = await StorageService.getToken();
        _tokenMedcen = await StorageService.getTokenMedcen();
        _user = await StorageService.getUserData();

        // Load UID Medcen and Instansi ID Medcen for chat permissions
        final prefs = await SharedPreferences.getInstance();
        _uidMedcen = prefs.getInt('uid_medcen');
        _instansiIdMedcen = prefs.getInt('instansi_id_medcen');

        debugPrint(
            '🔍 Token from storage: ${_token != null ? "EXISTS" : "NULL"}');
        debugPrint(
            '🔍 TokenMedcen from storage: ${_tokenMedcen != null ? "EXISTS" : "NULL"}');
        debugPrint(
            '🔍 User from storage: ${_user != null ? _user!.toJson() : "NULL"}');
        debugPrint('🔍 UID Medcen from storage: $_uidMedcen');
        debugPrint('🔍 Instansi ID Medcen from storage: $_instansiIdMedcen');

        // Jika token atau user data tidak ada, reset status login
        if (_token == null || _user == null) {
          debugPrint('⚠️ Missing token or user data, resetting login state');
          debugPrint('⚠️ Token is null: ${_token == null}');
          debugPrint('⚠️ User is null: ${_user == null}');
          _isLoggedIn = false;
          _token = null;
          _tokenMedcen = null;
          _user = null;
          await StorageService.clearAllData();
        } else {
          debugPrint('✅ Auth state successfully restored from storage');
          debugPrint('✅ Username: ${_user!.username}');
          debugPrint('✅ Name: ${_user!.nama}');
          debugPrint('✅ Role: ${_user!.role}');
        }
      } else {
        debugPrint('🔍 User not authenticated - clearing local state');
        _token = null;
        _tokenMedcen = null;
        _user = null;
      }
    } catch (e) {
      debugPrint('❌ Error during auth initialization: $e');
      _isLoggedIn = false;
      _token = null;
      _tokenMedcen = null;
      _user = null;
      // Jika terjadi error, bersihkan semua data untuk mencegah inkonsistensi
      await StorageService.clearAllData();
    }

    debugPrint(
        '🔍 Final auth state - isLoggedIn: $_isLoggedIn, hasToken: ${_token != null}, hasUser: ${_user != null}');
    debugPrint('🔍 === AUTH INITIALIZATION END ===');

    _isLoading = false;
    notifyListeners();

    // Fetch updated profile if user is logged in
    if (_isLoggedIn) {
      await _autoFetchProfile();
    }

    // Restore auto logout service from storage if user is logged in
    if (_isLoggedIn) {
      await AutoLogoutService.instance.restoreFromStorage(this);
    }
  }

  Future<bool> login(String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.wargakuBaseUrl}/v1/auth/login'),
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

        // Simpan token menggunakan StorageService (konsisten dengan key yang sama)
        await StorageService.saveToken(_token!);

        // Simpan tokenMedcen jika ada
        if (_tokenMedcen != null) {
          await StorageService.saveTokenMedcen(_tokenMedcen!);
        }

        // Selalu simpan user, walau hanya username
        _user = UserModel.fromJson({
          'username':
              username, // Gunakan username dari parameter login (lebih reliable)
          'nama': userData['nama'] ?? userData['name'] ?? '',
          'email': userData['email'] ?? '',
          'nomorTelepon': userData['nomorTelepon'] ??
              userData['noTelp'] ??
              userData['phone'] ??
              '',
          'nik': userData['nik'] ?? '', // NIK tetap diisi kosong jika tidak ada
        });

        debugPrint('🔍 User created after login: ${_user?.toJson()}');

        await StorageService.saveUserData(_user!);

        // Simpan status login persisten
        await StorageService.saveLoginState(true);

        // Simpan username untuk biometric
        await StorageService.saveUsername(username);

        // Simpan password temporary untuk update profile
        await StorageService.saveTempPassword(password);

        _errorMessage = null;
        _isLoading = false;
        _isLoggedIn = true;

        debugPrint(
            '🔍 AuthProvider: Login state updated - isLoggedIn: $_isLoggedIn');
        debugPrint('🔍 AuthProvider: User set - ${_user?.username}');
        debugPrint('🔍 AuthProvider: Token set - ${_token != null}');

        notifyListeners();

        // Fetch updated profile after successful login
        await _autoFetchProfile();

        // Auto-register FCM token for regular users (not OPD)
        _triggerFCMRegistration();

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

  // New login method that returns LoginResponse for handling different status codes
  Future<LoginResponse> loginWithResponse(
      String username, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.wargakuBaseUrl}/v1/auth/login'),
        body: {
          'username': username,
          'password': password,
        },
      );

      final data = jsonDecode(response.body);
      final loginResponse = LoginResponse.fromJson(data);

      debugPrint('🔍 Login response: ${response.body}');
      debugPrint('🔍 Login status: ${loginResponse.status}');
      debugPrint('🔍 Login statusCode: ${loginResponse.statusCode}');
      debugPrint('🔍 Login isSuccess: ${loginResponse.isSuccess}');

      // Always save tokenMedcen if available, regardless of status
      _tokenMedcen = loginResponse.tokenMedcen;
      _uidMedcen = loginResponse.uidMedcen;
      _instansiIdMedcen = loginResponse.instansiIdMedcen;

      if (_tokenMedcen != null) {
        await StorageService.saveTokenMedcen(_tokenMedcen!);
        debugPrint(
            '🔑 TokenMedcen saved: ${_tokenMedcen?.substring(0, 20)}...');
      }

      // Save UID Medcen and Instansi ID Medcen for chat permissions
      if (_uidMedcen != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('uid_medcen', _uidMedcen!);
        debugPrint('🔑 UID Medcen saved: $_uidMedcen');
      }

      if (_instansiIdMedcen != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('instansi_id_medcen', _instansiIdMedcen!);
        debugPrint('🔑 Instansi ID Medcen saved: $_instansiIdMedcen');
      }

      // Always save password temporary untuk update profile
      await StorageService.saveTempPassword(password);

      if (loginResponse.status) {
        if (loginResponse.isSuccess) {
          // Status code 200 - Normal successful login
          final userData = loginResponse.userData;
          final accessToken = userData?['access_token'];

          if (accessToken != null) {
            _token = accessToken;
            await StorageService.saveToken(_token!);

            // Save user data
            final userInfo = userData?['user'] ?? {'username': username};
            _user = UserModel.fromJson({
              'username':
                  username, // Gunakan username dari parameter login (lebih reliable)
              'nama': userInfo['nama'] ?? userInfo['name'] ?? '',
              'email': userInfo['email'] ?? '',
              'nomorTelepon': userInfo['nomorTelepon'] ??
                  userInfo['noTelp'] ??
                  userInfo['phone'] ??
                  '',
              'nik': userInfo['nik'] ?? '',
            });

            debugPrint(
                '🔍 User created after loginWithResponse: ${_user?.toJson()}');

            await StorageService.saveUserData(_user!);
            await StorageService.saveLoginState(true);

            // Simpan username untuk biometric
            await StorageService.saveUsername(username);

            _errorMessage = null;
            _isLoading = false;
            _isLoggedIn = true;

            debugPrint(
                '🔍 AuthProvider: Login state updated (loginWithResponse) - isLoggedIn: $_isLoggedIn');
            debugPrint('🔍 AuthProvider: User set - ${_user?.username}');
            debugPrint('🔍 AuthProvider: Token set - ${_token != null}');

            notifyListeners();

            debugPrint('🔍 About to call _autoFetchProfile...');
            await _autoFetchProfile();
            debugPrint('🔍 _autoFetchProfile completed');

            // Auto-register FCM token for regular users (not OPD)
            _triggerFCMRegistration();

            debugPrint(
                '🔍 Final state after login - isLoggedIn: $_isLoggedIn, user: ${_user?.username}');
          }
        } else if (loginResponse.needsEmailVerification) {
          // Status code 403 dengan status true dan access_token - Email verification needed
          _errorMessage = null;
          _isLoading = false;

          final userData = loginResponse.userData;
          final accessToken = userData?['access_token'];

          if (accessToken != null) {
            _token = accessToken;
            await StorageService.saveToken(_token!);
            debugPrint(
                '🔑 Access token saved for email verification: ${_token?.substring(0, 20)}...');
          }

          debugPrint(
              '📧 Email verification needed (statusCode: ${loginResponse.statusCode})');
          debugPrint(
              '🔑 Access token ${_token != null ? "saved" : "not available"}');
          notifyListeners();
        }
      }

      // Check for profile update needed (regardless of status)
      if (loginResponse.needsProfileUpdate) {
        // Message contains "redirect to webview" - Needs profile update
        _redirectUrl = loginResponse.redirectUrl;
        _errorMessage = null;
        _isLoading = false;

        debugPrint('🔄 Profile update needed - Redirect URL: $_redirectUrl');
        notifyListeners();
      } else if (!loginResponse.status &&
          !loginResponse.needsProfileUpdate &&
          !loginResponse.needsEmailVerification) {
        // Login failed with no special conditions
        _errorMessage = loginResponse.message;
        _isLoading = false;
        notifyListeners();
      }

      return loginResponse;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan jaringan';
      _isLoading = false;
      notifyListeners();

      return LoginResponse(
        status: false,
        message: 'Terjadi kesalahan jaringan',
        statusCode: 0,
      );
    }
  }

  // Logout function
  Future<void> logout(
      {bool isAutoLogout = false, bool clearRememberedAccounts = false}) async {
    _isLoading = true;
    notifyListeners();

    try {
      // Stop auto logout service
      AutoLogoutService.instance.stop();

      // Clear storage berdasarkan tipe logout
      if (isAutoLogout) {
        await StorageService.clearDataAutoLogout();
        debugPrint('⏰ Auto logout completed - biometric data preserved');
      } else {
        await StorageService.clearAllDataManualLogout();
        debugPrint('🧹 Manual logout completed - all data cleared');

        // Clear remembered accounts if requested
        if (clearRememberedAccounts) {
          await SavedAccountsService.clearAllAccounts();
          await SavedAccountsService.clearRememberedAccount();
          debugPrint('🧹 All saved and remembered accounts cleared');
        } else {
          // Only clear non-remembered accounts on manual logout
          await SavedAccountsService.clearNonRememberedAccounts();
          debugPrint('🧹 Non-remembered accounts cleared');
        }
      }

      // Clear state
      _isLoggedIn = false;
      _token = null;
      _tokenMedcen = null;
      _user = null;
      _errorMessage = null;
      _uidMedcen = null;
      _instansiIdMedcen = null;

      // Clear UID Medcen and Instansi ID Medcen from storage
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('uid_medcen');
      await prefs.remove('instansi_id_medcen');

      // Clear FCM token from SharedPreferences
      await prefs.remove('fcm_token');
      debugPrint('🔔 FCM token cleared from storage');

      debugPrint('User logged out successfully');
    } catch (e) {
      // Even if clearing fails, force logout
      _isLoggedIn = false;
      _token = null;
      _tokenMedcen = null;
      _user = null;
      _errorMessage = null;
      _uidMedcen = null;
      _instansiIdMedcen = null;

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

  // Fetch user profile from the new API endpoint
  Future<bool> fetchUserProfile() async {
    if (!_isLoggedIn || _token == null) {
      debugPrint('Cannot fetch profile: User not logged in or no token');
      return false;
    }

    try {
      debugPrint(
          'Fetching user profile with token: ${_token?.substring(0, 20)}...');

      final response = await http.get(
        Uri.parse('${AppConstants.wargakuBaseUrl}/v1/user'),
        headers: {
          'Authorization': 'Bearer $_token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      debugPrint('Profile fetch response status: ${response.statusCode}');
      debugPrint('Profile fetch response body: ${response.body}');

      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == true && jsonResponse['data'] != null) {
          debugPrint('🔍 fetchUserProfile: Profile data received successfully');

          // Parse user response model untuk mendapatkan event logout
          final userResponseModel = UserResponseModel.fromJson(jsonResponse);

          // Simpan username lama sebelum update (karena server mungkin tidak mengirim username)
          final oldUsername = _user?.username;

          // Update the user model with the fetched data
          final newUserData = UserModel.fromJson(jsonResponse['data']);

          debugPrint(
              '🔍 fetchUserProfile: New user data from API: ${newUserData.toJson()}');

          // Jika username dari server kosong tapi kita punya username lama, gunakan yang lama
          if (newUserData.username.isEmpty &&
              (oldUsername != null && oldUsername.isNotEmpty)) {
            _user = UserModel.fromJson({
              ...newUserData.toJson(),
              'username': oldUsername, // Pertahankan username lama
            });
            debugPrint(
                '🔄 Username preserved from previous data: $oldUsername');
          } else {
            _user = newUserData;
          }

          debugPrint(
              '🔍 fetchUserProfile: Final user data: ${_user?.toJson()}');

          // Save the updated user data to storage
          await StorageService.saveUserData(_user!);

          // CRITICAL: Ensure login state is preserved
          if (!_isLoggedIn) {
            debugPrint(
                '🔍 fetchUserProfile: Login state was lost, restoring...');
            _isLoggedIn = true;
          }

          // Initialize auto logout service jika ada event logout
          if (userResponseModel.data?.eventLogout.isNotEmpty == true) {
            AutoLogoutService.instance.initialize(
              userResponseModel.data!.eventLogout,
              this,
            );
          }

          debugPrint('Profile fetched and updated successfully');
          debugPrint('User role: ${_user!.role}');
          debugPrint('User is admin: ${_user!.isAdmin()}');
          debugPrint('User is user: ${_user!.isUser()}');
          debugPrint('🔍 fetchUserProfile: Final login state: $_isLoggedIn');

          notifyListeners();
          return true;
        } else {
          debugPrint(
              'Profile fetch failed: ${jsonResponse['message'] ?? 'Unknown error'}');
          debugPrint(
              '🔍 fetchUserProfile returning false - profile fetch failed');
          return false;
        }
      } else {
        debugPrint(
            'Profile fetch failed with status code: ${response.statusCode}');
        debugPrint('Response body: ${response.body}');
        debugPrint('🔍 fetchUserProfile returning false - HTTP error');
        return false;
      }
    } catch (e) {
      debugPrint('Error fetching user profile: $e');
      debugPrint('🔍 fetchUserProfile returning false - exception');
      return false;
    }
  }

  // Auto fetch profile after login or app start
  Future<void> _autoFetchProfile() async {
    debugPrint(
        '🔍 _autoFetchProfile called - isLoggedIn: $_isLoggedIn, token: ${_token != null}');
    if (_isLoggedIn && _token != null) {
      debugPrint('🔍 Calling fetchUserProfile...');
      final success = await fetchUserProfile();
      debugPrint('🔍 fetchUserProfile completed with success: $success');

      if (!success) {
        debugPrint('🔍 fetchUserProfile failed, but maintaining login state');
        // Even if profile fetch fails, maintain the login state
        // The user is still logged in with the data we have
      }
    } else {
      debugPrint('🔍 Skipping fetchUserProfile - not logged in or no token');
    }
  }

  // Method untuk force refresh authentication state
  Future<void> refreshAuthState() async {
    await initializeAuth();
  }

  // Check if can auto re-login with biometric after session timeout
  Future<bool> canAutoReloginWithBiometric() async {
    return await StorageService.hasBiometricDataForRelogin();
  }

  // Auto re-login with biometric after session timeout
  Future<bool> autoReloginWithBiometric() async {
    try {
      _isLoading = true;
      notifyListeners();

      debugPrint('🔄 Attempting auto re-login with biometric...');

      final credentials =
          await _biometricService.authenticateAndGetCredentials();
      if (credentials != null) {
        final success =
            await login(credentials['username']!, credentials['password']!);
        if (success) {
          debugPrint('✅ Auto re-login successful');
          return true;
        }
      }

      debugPrint('❌ Auto re-login failed');
      return false;
    } catch (e) {
      debugPrint('❌ Auto re-login error: $e');
      _errorMessage = 'Auto re-login gagal: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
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

  // Method untuk mengecek role user
  bool isAdmin() {
    return _user?.isAdmin() ?? false;
  }

  bool isUser() {
    return _user?.isUser() ?? true;
  }

  // Method untuk mendapatkan route berdasarkan role
  String getHomeRoute() {
    if (isAdmin()) {
      return '/admin-dashboard';
    } else {
      return '/main'; // atau route user dashboard
    }
  }

  // Method untuk update activity (untuk auto logout)
  void updateActivity() {
    AutoLogoutService.instance.updateLastActivity();
  }

  // Method untuk reset timers (untuk auto logout)
  void resetAutoLogoutTimers() {
    AutoLogoutService.instance.resetTimers();
  }

  // Debug method untuk memeriksa status auto logout
  Future<Map<String, dynamic>> getAutoLogoutStatus() async {
    return await AutoLogoutService.instance.checkSessionValidity();
  }

  // ========== BIOMETRIC METHODS ==========

  /// Check if biometric authentication is available on device
  Future<bool> isBiometricAvailable() async {
    return await _biometricService.isBiometricAvailable();
  }

  /// Check if biometric authentication is enabled for current user
  Future<bool> isBiometricEnabled() async {
    return await _biometricService.isBiometricEnabled();
  }

  /// Get biometric type name (fingerprint/Face ID/etc)
  Future<String> getBiometricTypeName() async {
    final types = await _biometricService.getAvailableBiometrics();
    return _biometricService.getBiometricTypeName(types);
  }

  /// Get username stored for biometric login
  Future<String?> getBiometricUsername() async {
    return await _biometricService.getBiometricUsername();
  }

  /// Enable biometric authentication for current user
  Future<bool> enableBiometric(String username, String password) async {
    // First validate if password is correct
    final isValidPassword = await validatePassword(password);

    if (!isValidPassword) {
      _errorMessage = 'Password tidak valid';
      notifyListeners();
      return false;
    }

    // If password is valid, proceed with enabling biometric
    final success = await _biometricService.enableBiometricLogin(
      username: username,
      password: password,
    );
    if (success) {
      notifyListeners();
    }
    return success;
  }

  /// Disable biometric authentication
  Future<bool> disableBiometric() async {
    final success = await _biometricService.disableBiometricLogin();
    if (success) {
      notifyListeners();
    }
    return success;
  }

  /// Login using biometric authentication
  Future<bool> loginWithBiometric() async {
    try {
      _isLoading = true;
      notifyListeners();

      final credentials =
          await _biometricService.authenticateAndGetCredentials();
      if (credentials != null) {
        // Perform login with stored credentials
        final success =
            await login(credentials['username']!, credentials['password']!);
        return success;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Autentikasi biometrik gagal: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Check if password is valid for current logged in user
  Future<bool> validatePassword(String password) async {
    if (!_isLoggedIn || _token == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.wargakuBaseUrl}/v1/auth/validate-password'),
        body: {
          'password': password,
        },
        headers: {
          'Authorization': 'Bearer $_token',
        },
      );

      _isLoading = false;
      notifyListeners();

      final data = jsonDecode(response.body);
      return data['status'] == true;
    } catch (e) {
      debugPrint('❌ Error validating password: $e');
      _isLoading = false;
      _errorMessage = 'Gagal memvalidasi password';
      notifyListeners();

      // Use fallback validation method if API call fails
      return await validatePasswordFallback(password);
    }
  }

  // Fallback password validation by attempting login with current username
  Future<bool> validatePasswordFallback(String password) async {
    try {
      if (_user?.username == null && _user?.email == null) return false;

      // Try to use username or email as identifier
      final identifier = _user?.username ?? _user?.email ?? '';

      final response = await http.post(
        Uri.parse('${AppConstants.wargakuBaseUrl}/v1/auth/login'),
        body: {
          'username': identifier,
          'password': password,
        },
      );

      final data = jsonDecode(response.body);
      return data['status'] == true;
    } catch (e) {
      debugPrint('❌ Error with fallback password validation: $e');
      return false;
    }
  }

  /// Auto-trigger FCM registration after successful login
  void _triggerFCMRegistration() {
    // We use a callback mechanism instead of direct import to avoid circular dependency
    // The FCM registration will be handled by the main app or specific screen
    debugPrint('🔔 AuthProvider: Auto-triggering FCM registration for user');
    debugPrint('   - User NIK: ${_user?.nik}');
    debugPrint('   - User Role: ${_user?.role}');
    debugPrint('   - Access Token available: ${_token != null}');

    // This will be handled by the calling context (main app, login screen, etc.)
    // that has access to FCMProvider
  }
}
