import 'package:flutter/foundation.dart';
import '../models/terms_and_conditions_model.dart';
import '../services/api_service.dart';

class TermsAndConditionsProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  TermsAndConditionsModel? _termsData;
  bool _isLoading = false;
  String? _errorMessage;
  String _lastLoadedVersion = '';

  // Getters
  TermsAndConditionsModel? get termsData => _termsData;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasData => _termsData != null;

  /// Load Terms and Conditions
  Future<void> loadTermsAndConditions(
      {String? accessToken, bool forceReload = false}) async {
    // Skip loading if data already exists and not forced to reload
    if (_termsData != null && !forceReload) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      TermsAndConditionsResponse response;

      if (accessToken != null && accessToken.isNotEmpty) {
        response = await _apiService.getTermsAndConditionsWithAuth(
          accessToken,
          idMTampilan: '1',
        );
      } else {
        // Use the updated method with id_m_tampilan parameter
        response = await _apiService.getTermsAndConditions(idMTampilan: '1');
      }

      if (response.success && response.data != null) {
        _termsData = response.data;
        _lastLoadedVersion = response.data!.version;
        _errorMessage = null;

        debugPrint('✅ Terms and Conditions loaded successfully');
        debugPrint('   Version: ${_termsData!.version}');
        debugPrint('   Title: ${_termsData!.title}');
      } else {
        _errorMessage = response.message.isNotEmpty
            ? response.message
            : 'Gagal memuat ketentuan layanan';

        debugPrint('❌ Failed to load Terms and Conditions: $_errorMessage');
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan saat memuat ketentuan layanan: $e';
      debugPrint('❌ Terms and Conditions loading error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load Terms and Conditions by specific version
  Future<void> loadTermsAndConditionsByVersion(String version) async {
    // Skip if already have this version loaded
    if (_termsData != null && _lastLoadedVersion == version) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response =
          await _apiService.getTermsAndConditionsByVersion(version);

      if (response.success && response.data != null) {
        _termsData = response.data;
        _lastLoadedVersion = version;
        _errorMessage = null;

        debugPrint(
            '✅ Terms and Conditions version $version loaded successfully');
      } else {
        _errorMessage = response.message.isNotEmpty
            ? response.message
            : 'Gagal memuat ketentuan layanan versi $version';

        debugPrint(
            '❌ Failed to load Terms and Conditions version $version: $_errorMessage');
      }
    } catch (e) {
      _errorMessage =
          'Terjadi kesalahan saat memuat ketentuan layanan versi $version: $e';
      debugPrint('❌ Terms and Conditions version loading error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Reload Terms and Conditions
  Future<void> reload({String? accessToken}) async {
    await loadTermsAndConditions(accessToken: accessToken, forceReload: true);
  }

  /// Clear data
  void clearData() {
    _termsData = null;
    _errorMessage = null;
    _lastLoadedVersion = '';
    notifyListeners();
  }

  /// Check if need to reload (for version checking)
  bool needsReload(String? currentVersion) {
    if (_termsData == null) return true;
    if (currentVersion == null) return false;
    return _lastLoadedVersion != currentVersion;
  }
}
