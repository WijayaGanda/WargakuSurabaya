class AppConstants {
  // App Info
  static const String appName = 'Aplikasi Pemerintah Surabaya';
  static const String appVersion = '1.0.0';

  // API Base URL
  static const String baseUrl = 'https://api-mc.surabaya.go.id/api/wargaku';
  static const String imageBaseUrl =
      'https://wargaku.surabaya.go.id/storage/images/applications';

  // API Endpoints
  static const String kategoriApplicationsEndpoint = '/applications/kategori';
  static const String applicationsEndpoint = '/applications';
  static const String eventsEndpoint = '/events';
  static const String kategoriEventsEndpoint = '/events/kategori';

  // Dummy Login Credentials
  static const String dummyNik = '1234567890123456'; // 16 digit
  static const String dummyPassword = '@Adminwargaku123';

  // SharedPreferences Keys
  static const String tokenKey = 'auth_token';
  static const String tokenMedcenKey = 'token_medcen';
  static const String isLoggedInKey = 'is_logged_in';
  static const String userDataKey = 'user_data';
  static const String bookmarkedLayananKey = 'bookmarked_layanan';
  static const String lastLoginTimeKey = 'last_login_time';
  static const String rememberLoginKey = 'remember_login';

  // Messages
  static const String noInternetMessage =
      'Tidak ada koneksi internet. Silakan periksa sambungan Anda.';
  static const String loginFailedMessage =
      'Login gagal. Periksa NIK dan password Anda.';
  static const String loadingMessage = 'Memuat data...';

  // Empty States
  static const String emptyLayananMessage = 'Belum ada layanan yang tersedia.';
  static const String emptyAgendaMessage = 'Belum ada agenda yang tersedia.';

  // Error Messages
  static const String errorLayananMessage =
      'Gagal memuat layanan. Silakan coba lagi.';
  static const String errorAgendaMessage = 'Gagal memuat agenda.';
}
