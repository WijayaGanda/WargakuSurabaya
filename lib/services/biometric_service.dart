import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:math';

class BiometricService {
  static const String _biometricEnabledKey = 'biometric_enabled';
  static const String _encryptedCredentialsKey = 'encrypted_credentials';
  static const String _biometricUserKey = 'biometric_user';

  final LocalAuthentication _localAuth = LocalAuthentication();

  // Check if biometric is available on device
  Future<bool> isBiometricAvailable() async {
    try {
      final bool isAvailable = await _localAuth.canCheckBiometrics;
      final bool isDeviceSupported = await _localAuth.isDeviceSupported();

      return isAvailable && isDeviceSupported;
    } on PlatformException {
      return false;
    }
  }

  // Get available biometric types
  Future<List<BiometricType>> getAvailableBiometrics() async {
    try {
      final List<BiometricType> availableBiometrics =
          await _localAuth.getAvailableBiometrics();

      return availableBiometrics;
    } on PlatformException {
      return [];
    }
  }

  // Check if biometric login is enabled by user
  Future<bool> isBiometricEnabled() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool(_biometricEnabledKey) ?? false;
    } catch (e) {
      debugPrint('❌ Error checking biometric enabled status: $e');
      return false;
    }
  }

  // Enable biometric login
  Future<bool> enableBiometricLogin({
    required String username,
    required String password,
  }) async {
    try {
      // First check if biometric is available
      final isAvailable = await isBiometricAvailable();
      if (!isAvailable) {
        return false;
      }

      // Authenticate user with biometric
      final bool isAuthenticated = await _localAuth.authenticate(
        localizedReason:
            'Verifikasi identitas untuk mengaktifkan login biometrik',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (!isAuthenticated) {
        return false;
      }

      // Store encrypted credentials
      final encryptedCredentials = _encryptCredentials(username, password);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_encryptedCredentialsKey, encryptedCredentials);
      await prefs.setString(_biometricUserKey, username);
      await prefs.setBool(_biometricEnabledKey, true);

      return true;
    } on PlatformException {
      return false;
    } catch (e) {
      return false;
    }
  }

  // Disable biometric login
  Future<bool> disableBiometricLogin() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove(_biometricEnabledKey);
      await prefs.remove(_encryptedCredentialsKey);
      await prefs.remove(_biometricUserKey);

      return true;
    } catch (e) {
      return false;
    }
  }

  // Authenticate with biometric and get stored credentials
  Future<Map<String, String>?> authenticateAndGetCredentials() async {
    try {
      // Check if biometric is enabled first
      final isEnabled = await isBiometricEnabled();
      if (!isEnabled) {
        return null;
      }

      // Authenticate user with biometric
      final bool isAuthenticated = await _localAuth.authenticate(
        localizedReason: 'Gunakan biometrik untuk masuk ke akun Anda',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (!isAuthenticated) {
        return null;
      }

      // Get stored credentials
      return await _getStoredCredentials();
    } on PlatformException {
      return null;
    } catch (e) {
      return null;
    }
  }

  // Get stored username for display
  Future<String?> getBiometricUsername() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final result = prefs.getString(_biometricUserKey);
      return result;
    } catch (e) {
      return null;
    }
  }

  // Simple encryption for storing credentials
  String _encryptCredentials(String username, String password) {
    try {
      final data = '$username:$password';
      final bytes = utf8.encode(data);
      final encoded = base64Encode(bytes);

      // Add a simple salt prefix
      final random = Random();
      final salt = random.nextInt(999).toString().padLeft(3, '0');

      return '$salt$encoded';
    } catch (e) {
      rethrow;
    }
  }

  // Simple decryption for retrieving credentials
  Map<String, String>? _decryptCredentials(String encrypted) {
    try {
      // Remove salt prefix (first 3 characters)
      final withoutSalt = encrypted.substring(3);
      final decoded = utf8.decode(base64Decode(withoutSalt));
      final parts = decoded.split(':');

      if (parts.length == 2) {
        return {
          'username': parts[0],
          'password': parts[1],
        };
      }
      return null;
    } catch (e) {
      debugPrint('❌ Error decrypting credentials: $e');
      return null;
    }
  }

  // Get stored credentials
  Future<Map<String, String>?> _getStoredCredentials() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encrypted = prefs.getString(_encryptedCredentialsKey);

      if (encrypted == null) {
        return null;
      }

      return _decryptCredentials(encrypted);
    } catch (e) {
      return null;
    }
  }

  // Get biometric type name for display
  String getBiometricTypeName(List<BiometricType> types) {
    if (types.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (types.contains(BiometricType.fingerprint)) {
      return 'Fingerprint';
    } else if (types.contains(BiometricType.iris)) {
      return 'Iris';
    } else {
      return 'Biometric';
    }
  }
}
