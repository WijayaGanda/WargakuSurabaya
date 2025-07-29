import 'package:flutter/material.dart';
import '../models/kategori_model.dart';
import '../models/application_model.dart';
import '../services/api_service.dart';

class LayananProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  List<KategoriModel> _kategoriList = [];
  List<ApplicationModel> _applicationsList = [];
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  List<KategoriModel> get kategoriList => _kategoriList;
  List<ApplicationModel> get applicationsList => _applicationsList;
  String? get errorMessage => _errorMessage;

  // Setter for error message
  set errorMessage(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // Fetch app list with new API
  Future<void> fetchAppList({String? accessToken}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (accessToken == null || accessToken.isEmpty) {
        throw Exception('Harap Login untuk mengakses layanan');
      }

      final result = await _apiService.getAppList(accessToken);
      _kategoriList =
          (result['categories'] as List<dynamic>).cast<KategoriModel>();
      _applicationsList =
          (result['applications'] as List<dynamic>).cast<ApplicationModel>();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch kategori applications - keep for backward compatibility
  Future<void> fetchKategoriApplications({
    int? id,
    String? urutan,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _kategoriList = await _apiService.getKategoriApplications(
        id: id,
        urutan: urutan,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch applications - keep for backward compatibility
  Future<void> fetchApplications({
    int? applicationCategoriesId,
    String? nameCategories,
    String? nameApplications,
    String? visibility = 'public',
    String? urutan,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _applicationsList = await _apiService.getApplications(
        applicationCategoriesId: applicationCategoriesId,
        nameCategories: nameCategories,
        nameApplications: nameApplications,
        visibility: visibility,
        urutan: urutan,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Get applications by category
  List<ApplicationModel> getApplicationsByCategory(int categoryId) {
    return _applicationsList
        .where((app) => app.kategoriId == categoryId)
        .toList();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
