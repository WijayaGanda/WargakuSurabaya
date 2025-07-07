import 'package:flutter/material.dart';
import '../models/keluhan_model.dart';
import '../services/api_service.dart';

class KeluhanProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  List<KeluhanModel> _keluhanList = [];
  String? _errorMessage;

  // Getters
  bool get isLoading => _isLoading;
  List<KeluhanModel> get keluhanList => _keluhanList;
  String? get errorMessage => _errorMessage;

  // Fetch keluhan history
  Future<void> fetchKeluhanHistory(String tokenMedcen) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.getKeluhanHistory(tokenMedcen);

      if (response.status) {
        _keluhanList = response.result;
        // Sort by date (newest first)
        _keluhanList
            .sort((a, b) => b.tanggalKeluhan.compareTo(a.tanggalKeluhan));
      } else {
        _errorMessage = response.message ?? 'Gagal memuat riwayat keluhan';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      debugPrint('Error fetching keluhan history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear all data
  void clearData() {
    _keluhanList = [];
    _errorMessage = null;
    notifyListeners();
  }

  // Get keluhan by status
  List<KeluhanModel> getKeluhanByStatus(String status) {
    return _keluhanList
        .where(
            (keluhan) => keluhan.status.toLowerCase() == status.toLowerCase())
        .toList();
  }

  // Get statistics
  Map<String, int> getStatistics() {
    final stats = <String, int>{};
    for (final keluhan in _keluhanList) {
      final status = keluhan.status.toLowerCase();
      stats[status] = (stats[status] ?? 0) + 1;
    }
    return stats;
  }
}
