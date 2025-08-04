import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BookmarkProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Track bookmarked layanan IDs
  Set<int> _bookmarkedIds = <int>{};
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  Set<int> get bookmarkedIds => _bookmarkedIds;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Check if layanan is bookmarked
  bool isBookmarked(int layananId) {
    return _bookmarkedIds.contains(layananId);
  }

  // Load bookmarks from API (only for logged in users)
  Future<void> loadBookmarks(String? accessToken) async {
    if (accessToken == null || accessToken.isEmpty) {
      _bookmarkedIds.clear();
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Get app list which includes bookmark info
      final result = await _apiService.getAppList(accessToken);
      final bookmarked = <int>{};

      // Extract bookmarked IDs from API response
      for (final category in result['categories']) {
        if (category['applications'] != null) {
          for (final app in category['applications']) {
            if (app['bookmark'] != null) {
              bookmarked.add(app['id'] as int);
            }
          }
        }
      }

      _bookmarkedIds = bookmarked;
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  // Toggle bookmark status
  Future<bool> toggleBookmark(int layananId, String? accessToken) async {
    if (accessToken == null || accessToken.isEmpty) {
      return false;
    }

    try {
      final result = await _apiService.setBookmark(accessToken, layananId);

      if (result['success'] == true) {
        // Update local state based on current status
        if (_bookmarkedIds.contains(layananId)) {
          _bookmarkedIds.remove(layananId);
        } else {
          _bookmarkedIds.add(layananId);
        }

        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] ?? 'Gagal mengubah bookmark';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Add bookmark
  Future<bool> addBookmark(int layananId, String? accessToken) async {
    if (accessToken == null ||
        accessToken.isEmpty ||
        _bookmarkedIds.contains(layananId)) {
      return false;
    }

    try {
      final result = await _apiService.setBookmark(accessToken, layananId);

      if (result['success'] == true) {
        _bookmarkedIds.add(layananId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] ?? 'Gagal menambah bookmark';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Remove bookmark
  Future<bool> removeBookmark(int layananId, String? accessToken) async {
    if (accessToken == null ||
        accessToken.isEmpty ||
        !_bookmarkedIds.contains(layananId)) {
      return false;
    }

    try {
      final result = await _apiService.setBookmark(accessToken, layananId);

      if (result['success'] == true) {
        _bookmarkedIds.remove(layananId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = result['message'] ?? 'Gagal menghapus bookmark';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  // Clear all bookmarks (for logout)
  void clearBookmarks() {
    _bookmarkedIds.clear();
    _errorMessage = null;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Sync bookmarks from layanan list (when fetching layanan)
  void syncBookmarksFromLayananList(List<dynamic> applications) {
    final bookmarked = <int>{};

    for (final category in applications) {
      if (category['applications'] != null) {
        for (final app in category['applications']) {
          if (app['bookmark'] != null) {
            bookmarked.add(app['id'] as int);
          }
        }
      }
    }

    if (bookmarked != _bookmarkedIds) {
      _bookmarkedIds = bookmarked;
      notifyListeners();
    }
  }
}
