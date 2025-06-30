import 'package:flutter/material.dart';
import '../models/event_model.dart';
import '../models/kategori_event_model.dart';
import '../services/api_service.dart';

class AgendaProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  bool _isLoading = false;
  List<EventModel> _eventsList = [];
  List<KategoriEventModel> _kategoriEventsList = [];
  String? _errorMessage;
  String _selectedUrutan = 'terbaru';

  // Getters
  bool get isLoading => _isLoading;
  List<EventModel> get eventsList => _eventsList;
  List<KategoriEventModel> get kategoriEventsList => _kategoriEventsList;
  String? get errorMessage => _errorMessage;
  String get selectedUrutan => _selectedUrutan;

  // Set urutan
  void setUrutan(String urutan) {
    _selectedUrutan = urutan;
    notifyListeners();
  }

  // Fetch events
  Future<void> fetchEvents({
    int? bulan,
    int? tahun,
    String? agenda,
    String? kategori,
    String? urutan,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _eventsList = await _apiService.getEvents(
        // bulan: null, // Kosongkan bulan untuk mendapatkan semua agenda
        // tahun: null, // Kosongkan tahun untuk mendapatkan data tahun terbaru
        agenda: agenda ?? 'agenda_indonesia',
        kategori: kategori,
        urutan: urutan ?? _selectedUrutan,
      );
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch kategori events
  Future<void> fetchKategoriEvents({
    int? idCategoryEvent,
  }) async {
    try {
      _kategoriEventsList = await _apiService.getKategoriEvents(
        idCategoryEvent: idCategoryEvent,
      );
      notifyListeners();
    } catch (e) {
      // Silent fail for kategori, tidak perlu loading state
      _kategoriEventsList = [];
      notifyListeners();
    }
  }

  // Get events by category
  List<EventModel> getEventsByCategory(int categoryId) {
    return _eventsList.where((event) => event.kategoriId == categoryId).toList();
  }

  // Get events by month
  List<EventModel> getEventsByMonth(int month, int year) {
    return _eventsList.where((event) {
      if (event.startDate != null) {
        return event.startDate!.month == month && event.startDate!.year == year;
      }
      return false;
    }).toList();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
