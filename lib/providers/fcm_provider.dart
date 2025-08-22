import 'package:flutter/foundation.dart';
import '../services/fcm_service.dart';
import '../services/notification_service.dart';

class FCMProvider with ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  bool _isInitialized = false;
  bool _isRegistering = false;
  bool _isRegistered = false;
  String? _lastRegistrationError;
  String? _lastRegistrationMessage;
  String? _fcmToken;
  String? _registeredForNik; // Track which NIK is currently registered
  String? _registeredWithToken; // Track which token was used for registration

  // Getters
  bool get isInitialized => _isInitialized;
  bool get isRegistering => _isRegistering;
  bool get isRegistered => _isRegistered;
  String? get lastRegistrationError => _lastRegistrationError;
  String? get lastRegistrationMessage => _lastRegistrationMessage;
  String? get fcmToken => _fcmToken;
  String? get registeredForNik => _registeredForNik;

  /// Initialize FCM service
  Future<void> initializeFCM() async {
    if (_isInitialized) {
      debugPrint('🔔 FCM already initialized');
      return;
    }

    try {
      debugPrint('🔔 FCMProvider: Initializing FCM...');

      await FCMService.initialize();
      _fcmToken = FCMService.fcmToken;
      _isInitialized = FCMService.isInitialized;

      debugPrint('✅ FCMProvider: FCM initialized successfully');
      debugPrint('🔑 FCM Token: ${_fcmToken?.substring(0, 20)}...');

      notifyListeners();
    } catch (e) {
      debugPrint('❌ FCMProvider: Error initializing FCM: $e');
      _isInitialized = false;
      notifyListeners();
    }
  }

  /// Register FCM token for the current user (only for role 'user')
  Future<bool> registerFCMTokenForUser({
    required String accessToken,
    required String nik,
    required String role,
  }) async {
    // Only register for users with role 'user', not for OPD
    if (role.toLowerCase() != 'user') {
      debugPrint(
          '🔔 FCMProvider: Skipping FCM registration - Role is not user: $role');
      return false;
    }

    if (accessToken.isEmpty || nik.isEmpty) {
      debugPrint(
          '❌ FCMProvider: Cannot register FCM - Missing access token or NIK');
      return false;
    }

    if (!_isInitialized) {
      debugPrint(
          '❌ FCMProvider: Cannot register FCM - Service not initialized');
      return false;
    }

    // Check if already registered for this user with same token
    final currentToken = FCMService.fcmToken;
    if (_isRegistered &&
        _registeredForNik == nik &&
        _registeredWithToken == currentToken &&
        currentToken != null) {
      debugPrint(
          '✅ FCMProvider: Already registered for NIK $nik with current token');
      return true;
    }

    _isRegistering = true;
    _lastRegistrationError = null;
    _lastRegistrationMessage = null;
    notifyListeners();

    try {
      debugPrint('📝 FCMProvider: Registering FCM token for user');
      debugPrint('   - NIK: $nik');
      debugPrint('   - Role: $role');
      debugPrint('   - Token: ${accessToken.substring(0, 10)}...');
      debugPrint(
          '   - Current FCM Token: ${currentToken?.substring(0, 20)}...');

      final result = await _notificationService.registerFCMToken(
        accessToken: accessToken,
        nik: nik,
      );

      if (result['success'] == true) {
        _isRegistered = true;
        _registeredForNik = nik;
        _registeredWithToken = currentToken;
        _lastRegistrationMessage =
            result['message'] ?? 'FCM token berhasil didaftarkan';
        _lastRegistrationError = null;

        debugPrint('✅ FCMProvider: FCM token registered successfully');
        debugPrint('   Message: $_lastRegistrationMessage');
        debugPrint('   Registered for NIK: $_registeredForNik');

        notifyListeners();
        return true;
      } else {
        _isRegistered = false;
        _registeredForNik = null;
        _registeredWithToken = null;
        _lastRegistrationError =
            result['message'] ?? 'Gagal mendaftarkan FCM token';
        _lastRegistrationMessage = null;

        debugPrint('❌ FCMProvider: Failed to register FCM token');
        debugPrint('   Error: $_lastRegistrationError');

        notifyListeners();
        return false;
      }
    } catch (e) {
      _isRegistered = false;
      _registeredForNik = null;
      _registeredWithToken = null;
      _lastRegistrationError =
          'Terjadi kesalahan saat mendaftarkan FCM token: $e';
      _lastRegistrationMessage = null;

      debugPrint('❌ FCMProvider: Exception during FCM registration: $e');

      notifyListeners();
      return false;
    } finally {
      _isRegistering = false;
      notifyListeners();
    }
  }

  /// Auto register FCM token after successful login
  Future<void> autoRegisterAfterLogin({
    required String accessToken,
    required String nik,
    required String role,
  }) async {
    try {
      debugPrint('🤖 FCMProvider: Auto-registering FCM token after login');

      // Add small delay to ensure everything is properly initialized
      await Future.delayed(const Duration(milliseconds: 1000));

      final success = await registerFCMTokenForUser(
        accessToken: accessToken,
        nik: nik,
        role: role,
      );

      if (success) {
        debugPrint('✅ FCMProvider: Auto-registration completed successfully');
      } else {
        debugPrint('❌ FCMProvider: Auto-registration failed');
      }
    } catch (e) {
      debugPrint('❌ FCMProvider: Error during auto-registration: $e');
    }
  }

  /// Refresh FCM token and re-register
  Future<bool> refreshAndRegister({
    required String accessToken,
    required String nik,
    required String role,
  }) async {
    try {
      debugPrint('🔄 FCMProvider: Refreshing FCM token...');

      final newToken = await FCMService.refreshToken();
      if (newToken != null) {
        _fcmToken = newToken;
        debugPrint('✅ FCMProvider: FCM token refreshed');

        // Re-register with new token
        return await registerFCMTokenForUser(
          accessToken: accessToken,
          nik: nik,
          role: role,
        );
      } else {
        debugPrint('❌ FCMProvider: Failed to refresh FCM token');
        return false;
      }
    } catch (e) {
      debugPrint('❌ FCMProvider: Error refreshing FCM token: $e');
      return false;
    }
  }

  /// Clear registration status
  void clearRegistrationStatus() {
    _isRegistered = false;
    _registeredForNik = null;
    _registeredWithToken = null;
    _lastRegistrationError = null;
    _lastRegistrationMessage = null;
    notifyListeners();
  }

  /// Reset FCM provider state (called on logout)
  void reset() {
    _isInitialized = false;
    _isRegistering = false;
    _isRegistered = false;
    _registeredForNik = null;
    _registeredWithToken = null;
    _lastRegistrationError = null;
    _lastRegistrationMessage = null;
    _fcmToken = null;
    notifyListeners();
    debugPrint('🔄 FCMProvider: State reset - ready for new user session');
  }

  /// Dispose FCM service
  Future<void> disposeFCM() async {
    try {
      await FCMService.dispose();
      reset();
      debugPrint('🗑️ FCMProvider: FCM service disposed');
    } catch (e) {
      debugPrint('❌ FCMProvider: Error disposing FCM service: $e');
    }
  }
}
