import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import 'package:wargakuv3/utils/constants.dart';

class ForgotPasswordProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _successMessage;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  String? get successMessage => _successMessage;
  String? get errorMessage => _errorMessage;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setSuccessMessage(String? message) {
    _successMessage = message;
    _errorMessage = null;
    notifyListeners();
  }

  void _setErrorMessage(String? message) {
    _errorMessage = message;
    _successMessage = null;
    notifyListeners();
  }

  void clearMessages() {
    _successMessage = null;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> sendForgotPasswordRequest(String email) async {
    _setLoading(true);
    clearMessages();

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.wargakuBaseUrl}/v1/forgot-password'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({
          'email': email,
        }),
      );

      final responseData = json.decode(response.body);

      if (response.statusCode == 200 && responseData['status'] == true) {
        _setSuccessMessage(responseData['message'] ??
            'Link reset password telah dikirim ke email.');
        _setLoading(false);
        return true;
      } else if (response.statusCode == 404) {
        _setErrorMessage('Email tidak terdaftar dalam sistem.');
        _setLoading(false);
        return false;
      } else if (response.statusCode == 422) {
        // Validation error
        String errorMessage = 'Format email tidak valid.';
        if (responseData['errors'] != null &&
            responseData['errors']['email'] != null) {
          errorMessage = responseData['errors']['email'][0];
        } else if (responseData['message'] != null) {
          errorMessage = responseData['message'];
        }
        _setErrorMessage(errorMessage);
        _setLoading(false);
        return false;
      } else {
        _setErrorMessage(
            responseData['message'] ?? 'Terjadi kesalahan. Silakan coba lagi.');
        _setLoading(false);
        return false;
      }
    } catch (e) {
      _setErrorMessage(
          'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.');
      _setLoading(false);
      return false;
    }
  }
}
