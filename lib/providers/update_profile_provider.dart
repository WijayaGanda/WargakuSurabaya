import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:wargakuv3/utils/constants.dart';
import '../models/profile_model.dart';
import '../services/storage_service.dart';

class UpdateProfileProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isUpdating = false;
  ProfileData? _profileData;
  String? _errorMessage;
  String? _successMessage;

  // Getters
  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;
  ProfileData? get profileData => _profileData;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  // Clear messages
  void clearMessages() {
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }

  // Fetch profile data from API
  Future<void> fetchProfile() async {
    debugPrint('🔄 UpdateProfileProvider.fetchProfile() started');
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Get token from storage
      final tokenMedcen = await StorageService.getTokenMedcen();
      debugPrint('🔑 Token MedCen: ${tokenMedcen?.substring(0, 20)}...');

      if (tokenMedcen == null) {
        throw Exception('Token tidak ditemukan. Silakan login ulang.');
      }

      final response = await http.get(
        Uri.parse('${AppConstants.medCenBaseUrl}/mediacenter/profile'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'TOKEN': tokenMedcen,
        },
      );

      debugPrint('📡 Profile API Response Status: ${response.statusCode}');
      debugPrint('📡 Profile API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final profileResponse = ProfileResponse.fromJson(jsonData);

        if (profileResponse.isSuccess && profileResponse.result != null) {
          _profileData = profileResponse.result;
          debugPrint('✅ Profile data loaded successfully');
          debugPrint('👤 Profile Name: ${_profileData?.name}');
          debugPrint('� Profile Email: ${_profileData?.email}');
        } else {
          throw Exception('Gagal memuat data profile');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Sesi telah berakhir. Silakan login ulang.');
      } else {
        throw Exception(
            'Gagal memuat data profile. Status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error fetching profile: $e');
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user profile using new endpoint
  Future<bool> updateUserProfile(String newPhoneNumber, String password) async {
    debugPrint('🔄 UpdateProfileProvider.updateUserProfile() started');
    debugPrint('📱 New phone number: $newPhoneNumber');

    _isUpdating = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      // Validate phone number format
      if (newPhoneNumber.isEmpty) {
        throw Exception('Nomor telepon tidak boleh kosong');
      }

      if (!RegExp(r'^08[0-9]{8,11}$').hasMatch(newPhoneNumber)) {
        throw Exception(
            'Format nomor telepon tidak valid. Harus diawali 08 dan 10-13 digit');
      }

      // Validate password
      if (password.isEmpty) {
        throw Exception('Password tidak boleh kosong');
      }

      if (password.length < 6) {
        throw Exception('Password minimal 6 karakter');
      }

      // Get current profile data
      if (_profileData == null) {
        throw Exception(
            'Data profile tidak ditemukan. Silakan refresh halaman.');
      }

      // Prepare form data according to API requirements - endpoint v2 (no token required)
      final Map<String, String> requestData = {
        'name': _profileData!.name ?? '',
        'phone': newPhoneNumber,
        'address':
            _profileData!.alamatNik ?? _profileData!.kelurahanId?.name ?? '',
        'kelurahan': _profileData!.kelurahanId?.name ?? '',
        'kecamatan': _profileData!.kecamatanId?.name ?? '',
        'provinsi': 'Jawa Timur',
        'kota_kabupaten': 'Kota Surabaya',
        'nik': _profileData!.nik ?? '',
        'email': _profileData!.email ?? '',
        'sex': _profileData!.jenisKelamin == 'perempuan'
            ? 'Perempuan'
            : 'Laki-laki',
        'password': password,
        // Removed: date_of_birth, status, is_surabaya - set to empty as requested
      };

      debugPrint(
          '📤 Sending update request with data: ${requestData.keys.toList()}');

      final response = await http.post(
        Uri.parse('${AppConstants.wargakuBaseUrl}/v1/update-user-v2'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
        },
        body: requestData,
      );

      debugPrint('📡 Update API Response Status: ${response.statusCode}');
      debugPrint('📡 Update API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);

        if (jsonData['status'] == true || jsonData['success'] == true) {
          _successMessage = 'Profile berhasil diperbarui';
          debugPrint('✅ Profile updated successfully');

          // Clear any stored temporary password after successful update
          await StorageService.removeTempPassword();

          // Refresh profile data after successful update
          await fetchProfile();

          return true;
        } else {
          final errorMessage = jsonData['message'] ??
              jsonData['error'] ??
              'Gagal memperbarui profile';
          throw Exception(errorMessage);
        }
      } else if (response.statusCode == 401) {
        throw Exception('Sesi telah berakhir. Silakan login ulang.');
      } else if (response.statusCode == 422) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        final errors = jsonData['errors'] as Map<String, dynamic>?;
        if (errors != null) {
          final errorMessages = <String>[];
          errors.forEach((key, value) {
            if (value is List) {
              errorMessages.addAll(value.cast<String>());
            } else if (value is String) {
              errorMessages.add(value);
            }
          });
          throw Exception(errorMessages.join(', '));
        } else {
          throw Exception('Data tidak valid. Silakan periksa kembali.');
        }
      } else {
        throw Exception(
            'Gagal memperbarui profile. Status: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error updating profile: $e');
      _errorMessage = e.toString();
      return false;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  // Get actual password from storage (not masked)
  Future<String> getActualPassword() async {
    try {
      final password = await StorageService.getTempPassword();
      if (password != null && password.isNotEmpty) {
        return password;
      }
      return ''; // Return empty if no password found
    } catch (e) {
      debugPrint('❌ Error getting password: $e');
      return '';
    }
  }

  // Get password from storage for display (masked)
  Future<String> getPasswordMasked() async {
    try {
      final password = await StorageService.getTempPassword();
      if (password != null && password.isNotEmpty) {
        // Convert password to asterisks
        return '*' * password.length;
      }
      return '***********'; // Default masked password
    } catch (e) {
      debugPrint('❌ Error getting password: $e');
      return '***********';
    }
  }

  // Reset provider state
  void reset() {
    _isLoading = false;
    _isUpdating = false;
    _profileData = null;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();
  }
}
