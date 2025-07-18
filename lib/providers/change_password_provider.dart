import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:wargakuv3/utils/constants.dart';
import '../services/storage_service.dart';
import '../screens/main_screen.dart';
import '../main.dart';
import 'auth_provider.dart';

class ChangePasswordProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _successMessage;

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // Clear messages
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  // Auto logout after successful password change
  Future<void> autoLogoutAfterPasswordChange() async {
    try {
      debugPrint('🔐 Starting auto logout process...');

      // Get current context from navigator
      final context = navigatorKey.currentContext;
      if (context == null) {
        debugPrint('🔐 No context available for logout');
        return;
      }

      // Show success snackbar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(successMessage ?? 'Password berhasil diubah'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          duration: const Duration(seconds: 2),
        ),
      );

      // Wait 2 seconds
      await Future.delayed(const Duration(seconds: 2));

      // Show logout countdown
      if (navigatorKey.currentContext != null) {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          SnackBar(
            content: const Text('Logout otomatis dalam 3 detik...'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            duration: const Duration(seconds: 3),
          ),
        );
      }

      // Wait 3 seconds
      await Future.delayed(const Duration(seconds: 3));

      // Perform logout
      final authProvider = Provider.of<AuthProvider>(
          navigatorKey.currentContext!,
          listen: false);
      await authProvider.logout();
      debugPrint('🔐 Logout completed successfully');

      // Navigate to main screen
      navigatorKey.currentState?.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const MainScreen(),
        ),
        (route) => false,
      );

      debugPrint('🔐 Navigation to MainScreen completed');
    } catch (e, stackTrace) {
      debugPrint('🔐 Error during auto logout: $e');
      debugPrint('🔐 Stack trace: $stackTrace');
    }
  }

  // Change password method
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
    required String confirmPassword,
    String? suffix,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      // Validate passwords match
      if (newPassword != confirmPassword) {
        _errorMessage = 'Password baru dan konfirmasi password tidak cocok';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Get user data and tokens
      final token = await StorageService.getToken();
      final tokenMedcen = await StorageService.getTokenMedcen();
      final userData = await StorageService.getUserData();

      debugPrint(
          '🔄 Tokens - Main: ${token != null ? 'Present' : 'Missing'}, MedCen: ${tokenMedcen != null ? 'Present' : 'Missing'}');
      debugPrint('🔄 TokenMedcen value: ${tokenMedcen ?? 'null'}');

      if (token == null || userData == null) {
        _errorMessage = 'Sesi login telah berakhir';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Get NIK from user data
      final nik = userData.nik;
      if (nik.isEmpty) {
        _errorMessage = 'NIK tidak ditemukan';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // FIRST API CALL: Media Center API
      // if (tokenMedcen != null && tokenMedcen.isNotEmpty) {
      //   debugPrint(
      //       '🔄 Changing password in Media Center API using tokenMedcen');

      //   // For Media Center API, we don't need NIK, just use the token
      //   // Try different field names that might be expected by Media Center API
      //   final Map<String, dynamic> mcRequestBody = {
      //     'old_password': oldPassword,
      //     'new_password': newPassword,
      //     'confirm_password': confirmPassword,
      //   };

      //   // Add suffix if provided
      //   if (suffix != null && suffix.isNotEmpty) {
      //     mcRequestBody['suffix'] = suffix;
      //   }

      //   debugPrint('🔄 Media Center request body: $mcRequestBody');

      //   final mcResponse = await http.post(
      //     Uri.parse(
      //         'https://api-mc.surabaya.go.id/api/mediacenter/gantipassword'),
      //     headers: {
      //       'token': tokenMedcen,
      //       'Content-Type': 'application/x-www-form-urlencoded',
      //       'Accept': 'application/json',
      //     },
      //     body: mcRequestBody,
      //   );

      //   debugPrint(
      //       '🔄 Media Center API response status: ${mcResponse.statusCode}');
      //   debugPrint('🔄 Media Center API response body: ${mcResponse.body}');

      //   // Let's also try if the response is successful but we need to check different status field
      //   try {
      //     final mcData = jsonDecode(mcResponse.body);
      //     debugPrint('🔄 Media Center parsed response: $mcData');

      //     if (mcResponse.statusCode != 200) {
      //       _errorMessage = mcData['message'] ??
      //           'Gagal mengubah password di Media Center (HTTP ${mcResponse.statusCode})';
      //       _isLoading = false;
      //       notifyListeners();
      //       return false;
      //     }

      //     if (mcData['status'] != true) {
      //       _errorMessage =
      //           'Media Center: ${mcData['message'] ?? 'Gagal mengubah password di Media Center'}';
      //       _isLoading = false;
      //       notifyListeners();
      //       return false;
      //     }

      //     debugPrint('✅ Media Center password change successful');
      //   } catch (e) {
      //     debugPrint('❌ Error parsing Media Center response: $e');
      //     _errorMessage = 'Error parsing Media Center response: $e';
      //     _isLoading = false;
      //     notifyListeners();
      //     return false;
      //   }
      // } else {
      //   debugPrint('⚠️ TokenMedcen not available, skipping Media Center API');
      // }

      // SECOND API CALL: Main Wargaku API
      // Prepare request body for main API (different field names)
      final Map<String, dynamic> mainRequestBody = {
        'nik': nik,
        'old_password': oldPassword,
        'password': newPassword,
        'password_confirmation': confirmPassword,
      };

      // Add suffix if provided
      if (suffix != null && suffix.isNotEmpty) {
        mainRequestBody['suffix'] = suffix;
      }

      debugPrint('🔄 Changing password in main Wargaku API for NIK: $nik');
      debugPrint('🔄 Wargaku request body: $mainRequestBody');

      final response = await http.post(
        Uri.parse('${AppConstants.wargakuBaseUrl}/v1/change-password'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: mainRequestBody,
      );

      debugPrint('🔄 Main API response status: ${response.statusCode}');
      debugPrint('🔄 Main API response body: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['status'] == true) {
        debugPrint('✅ Main API password change successful');
        _successMessage = data['message'] ?? 'Password berhasil diubah';
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        debugPrint('❌ Main API password change failed: ${data['message']}');
        _errorMessage = data['message'] ?? 'Gagal mengubah password';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error changing password: $e');
      _errorMessage = 'Terjadi kesalahan jaringan';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
