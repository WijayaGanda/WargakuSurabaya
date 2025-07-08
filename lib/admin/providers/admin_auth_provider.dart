import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/storage_service.dart';

class AdminAuthProvider with ChangeNotifier {
  // Dummy admin credentials
  static const String _adminUsername = 'admin';
  static const String _adminEmail = 'admin@wargaku.com';
  static const String _adminPassword = 'Admin@123456';

  bool _isLoading = false;
  bool _isLoggedIn = false;
  UserModel? _adminUser;
  String? _adminToken;
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isLoggedIn => _isLoggedIn;
  UserModel? get adminUser => _adminUser;
  String? get adminToken => _adminToken;
  String? get errorMessage => _errorMessage;

  /// Validasi credentials admin
  bool _validateAdminCredentials(String username, String password) {
    return (username == _adminUsername || username == _adminEmail) && password == _adminPassword;
  }

  /// Login admin dengan dummy credentials
  Future<bool> loginAdmin(String username, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Simulasi delay network
      await Future.delayed(const Duration(milliseconds: 800));

      if (!_validateAdminCredentials(username, password)) {
        _errorMessage = 'Username atau password admin salah';
        return false;
      }

      // Buat dummy admin user
      _adminUser = UserModel(
        username: _adminUsername,
        nik: '1234567890123456',
        nama: 'Administrator',
        email: 'admin@wargaku.com',
        nomorTelepon: '08123456789',
        jenisKelamin: 'Laki-laki',
        kecamatan: 'Admin Area',
        kelurahan: 'Admin Village',
        alamat: 'Kantor Admin Wargaku',
        dateOfBirth: '1990-01-01',
        status: 'active',
        role: 'admin',
      );

      // Generate dummy token
      _adminToken = 'admin_token_${DateTime.now().millisecondsSinceEpoch}';
      _isLoggedIn = true;

      // Simpan ke storage
      await StorageService.saveUserData(_adminUser!);
      await StorageService.saveToken(_adminToken!);
      await StorageService.saveLoginState(true);

      debugPrint('✅ Admin login successful: ${_adminUser!.nama}');
      return true;

    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat login admin';
      debugPrint('❌ Admin login error: $e');
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Initialize admin auth dari storage
  Future<void> initializeAdminAuth() async {
    _isLoading = true;
    notifyListeners();

    try {
      // Cek apakah ada session admin tersimpan
      final storedUser = await StorageService.getUserData();
      final storedToken = await StorageService.getToken();
      final isAuthenticated = await StorageService.isAuthenticated();

      if (isAuthenticated && storedUser?.role == 'admin' && storedToken != null) {
        _adminUser = storedUser;
        _adminToken = storedToken;
        _isLoggedIn = true;
        
        debugPrint('✅ Admin session restored: ${_adminUser!.nama}');
      }
    } catch (e) {
      debugPrint('❌ Error initializing admin auth: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Logout admin
  Future<void> logoutAdmin() async {
    try {
      // Clear storage
      await StorageService.removeUserData();
      await StorageService.removeToken();
      await StorageService.saveLoginState(false);

      // Clear local state
      _adminUser = null;
      _adminToken = null;
      _isLoggedIn = false;
      _errorMessage = null;

      debugPrint('✅ Admin logout successful');
      notifyListeners();
    } catch (e) {
      debugPrint('❌ Error during admin logout: $e');
    }
  }

  /// Check apakah username adalah admin
  static bool isAdminUsername(String username) {
    return username == _adminUsername || username == _adminEmail;
  }

  /// Get admin username untuk reference
  static String get adminUsername => _adminUsername;

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Check apakah token valid
  bool isValidAdminToken() {
    return _adminToken != null && 
           _adminToken!.startsWith('admin_token_') && 
           _isLoggedIn;
  }

  /// Get admin profile info
  Map<String, String> getAdminProfile() {
    if (_adminUser == null) return {};
    
    return {
      'username': _adminUser!.username,
      'nama': _adminUser!.nama,
      'email': _adminUser!.email,
      'role': _adminUser!.role,
      'nomorTelepon': _adminUser!.nomorTelepon ?? '',
      'alamat': _adminUser!.alamat ?? '',
    };
  }
}
