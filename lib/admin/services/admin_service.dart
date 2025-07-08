/// ADMIN SERVICE
/// 
/// Service untuk handle operasi admin seperti:
/// - Validasi credentials
/// - Management session admin
/// - Admin operations
/// 
/// DUMMY CREDENTIALS:
/// Username: admin
/// Password: Admin@123456

library admin_service;

class AdminService {
  // Dummy admin credentials - hanya satu admin
  static const String adminUsername = 'admin';
  static const String adminEmail = 'admin@wargaku.com';
  static const String adminPassword = 'Admin@123456';

  /// Validasi admin credentials
  static bool validateCredentials(String username, String password) {
    return (username == adminUsername || username == adminEmail) && password == adminPassword;
  }

  /// Check apakah username adalah admin
  static bool isAdminUsername(String username) {
    return username == adminUsername || username == adminEmail;
  }

  /// Get admin profile data
  static Map<String, dynamic> getAdminProfile() {
    return {
      'username': adminUsername,
      'nama': 'Administrator',
      'email': 'admin@wargaku.com',
      'role': 'admin',
      'level': 'admin',
      'nik': '1234567890123456',
      'nomorTelepon': '08123456789',
      'jenisKelamin': 'Laki-laki',
      'kecamatan': 'Admin Area',
      'kelurahan': 'Admin Village',
      'alamat': 'Kantor Admin Wargaku',
      'dateOfBirth': '1990-01-01',
      'status': 'active',
    };
  }

  /// Generate admin token
  static String generateAdminToken() {
    return 'admin_token_${DateTime.now().millisecondsSinceEpoch}';
  }

  /// Validate admin token format
  static bool isValidAdminToken(String? token) {
    return token != null && token.startsWith('admin_token_');
  }

  /// Admin logout - cleanup
  static Future<bool> logoutAdmin() async {
    // Simulasi cleanup process
    await Future.delayed(const Duration(milliseconds: 200));
    return true;
  }

  /// Get admin permissions
  static List<String> getAdminPermissions() {
    return [
      'view_all_pengaduan',
      'update_pengaduan_status',
      'manage_users',
      'view_statistics',
      'admin_dashboard',
    ];
  }

  /// Documentation untuk developer
  static String get documentation => '''
  
  🔐 ADMIN SERVICE DOCUMENTATION
  
  📋 Admin Credentials:
  Username: admin
  Password: Admin@123456
  
  🚀 Features:
  - Single admin account
  - Session management
  - Token validation
  - Admin operations
  
  ⚠️ Notes:
  - For development/testing only
  - Change credentials for production
  - Implement proper security measures
  
  ''';
}
