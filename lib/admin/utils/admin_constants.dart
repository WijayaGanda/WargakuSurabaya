/// ADMIN CONSTANTS
/// 
/// File ini berisi konstanta untuk sistem admin
/// Centralized admin configuration

library admin_constants;

class AdminConstants {
  // Admin Credentials
  static const String adminUsername = 'admin';
  static const String adminPassword = 'Admin@123456';
  
  // Admin Profile
  static const String adminName = 'Administrator';
  static const String adminEmail = 'admin@wargaku.com';
  static const String adminRole = 'admin';
  static const String adminNik = '1234567890123456';
  static const String adminPhone = '08123456789';
  static const String adminGender = 'Laki-laki';
  static const String adminKecamatan = 'Admin Area';
  static const String adminKelurahan = 'Admin Village';
  static const String adminAddress = 'Kantor Admin Wargaku';
  static const String adminBirthDate = '1990-01-01';
  static const String adminStatus = 'active';
  
  // Token Configuration
  static const String tokenPrefix = 'admin_token_';
  static const Duration sessionDuration = Duration(hours: 24);
  
  // Admin Permissions
  static const List<String> adminPermissions = [
    'view_all_pengaduan',
    'update_pengaduan_status',
    'manage_users',
    'view_statistics',
    'admin_dashboard',
    'delete_pengaduan',
    'export_data',
    'system_settings',
  ];
  
  // Admin Routes
  static const String adminDashboardRoute = '/admin-dashboard';
  static const String adminLoginRoute = '/admin-login';
  static const String adminPengaduanRoute = '/admin-pengaduan';
  
  // Password Policy
  static const int minPasswordLength = 8;
  static const bool requireUppercase = true;
  static const bool requireSpecialChar = true;
  static const bool requireNumbers = true;
  
  /// Validate password berdasarkan policy
  static bool isValidPassword(String password) {
    if (password.length < minPasswordLength) return false;
    
    if (requireUppercase && !password.contains(RegExp(r'[A-Z]'))) {
      return false;
    }
    
    if (requireSpecialChar && !password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
      return false;
    }
    
    if (requireNumbers && !password.contains(RegExp(r'[0-9]'))) {
      return false;
    }
    
    return true;
  }
  
  /// Get admin profile sebagai Map
  static Map<String, dynamic> getAdminProfile() {
    return {
      'username': adminUsername,
      'nama': adminName,
      'email': adminEmail,
      'role': adminRole,
      'nik': adminNik,
      'nomorTelepon': adminPhone,
      'jenisKelamin': adminGender,
      'kecamatan': adminKecamatan,
      'kelurahan': adminKelurahan,
      'alamat': adminAddress,
      'dateOfBirth': adminBirthDate,
      'status': adminStatus,
    };
  }
  
  /// Documentation
  static String get credentialsInfo => '''
  
  🔐 ADMIN CREDENTIALS
  
  Username: $adminUsername
  Password: $adminPassword
  
  📋 Password Policy:
  - Minimum $minPasswordLength characters
  - Contains uppercase letter
  - Contains special character (@, !, etc.)
  - Contains numbers
  
  ⚠️ For development/testing only
  
  ''';
}
