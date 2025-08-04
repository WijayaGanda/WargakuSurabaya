import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../utils/constants.dart';
import '../services/api_service.dart';

class BookmarkService {
  static BookmarkService? _instance;
  static BookmarkService get instance => _instance ??= BookmarkService._();

  BookmarkService._();

  final ApiService _apiService = ApiService();

  // Get bookmarked layanan IDs
  Future<Set<int>> getBookmarkedLayanan() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookmarkedJson = prefs.getString(AppConstants.bookmarkedLayananKey);

      if (bookmarkedJson == null) return <int>{};

      final List<dynamic> bookmarkedList = jsonDecode(bookmarkedJson);
      return bookmarkedList.map((id) => id as int).toSet();
    } catch (e) {
      return <int>{};
    }
  }

  // Add layanan to bookmark (with API integration)
  Future<bool> addBookmark(int layananId, [String? accessToken]) async {
    try {
      // If access token is provided, use API
      if (accessToken != null && accessToken.isNotEmpty) {
        final result = await _apiService.setBookmark(accessToken, layananId);
        if (result['success']) {
          // Also save locally for faster access
          final bookmarked = await getBookmarkedLayanan();
          bookmarked.add(layananId);
          await _saveBookmarks(bookmarked);
          return true;
        } else {
          // If API fails, still save locally as fallback
          final bookmarked = await getBookmarkedLayanan();
          bookmarked.add(layananId);
          return await _saveBookmarks(bookmarked);
        }
      } else {
        // Fallback to local storage only
        final bookmarked = await getBookmarkedLayanan();
        bookmarked.add(layananId);
        return await _saveBookmarks(bookmarked);
      }
    } catch (e) {
      // If anything fails, try to save locally
      try {
        final bookmarked = await getBookmarkedLayanan();
        bookmarked.add(layananId);
        return await _saveBookmarks(bookmarked);
      } catch (e2) {
        return false;
      }
    }
  }

  // Remove layanan from bookmark (with API integration)
  Future<bool> removeBookmark(int layananId, [String? accessToken]) async {
    try {
      // If access token is provided, use API
      if (accessToken != null && accessToken.isNotEmpty) {
        final result = await _apiService.setBookmark(accessToken, layananId);
        if (result['success']) {
          // Also remove locally for faster access
          final bookmarked = await getBookmarkedLayanan();
          bookmarked.remove(layananId);
          await _saveBookmarks(bookmarked);
          return true;
        } else {
          // If API fails, still remove locally as fallback
          final bookmarked = await getBookmarkedLayanan();
          bookmarked.remove(layananId);
          return await _saveBookmarks(bookmarked);
        }
      } else {
        // Fallback to local storage only
        final bookmarked = await getBookmarkedLayanan();
        bookmarked.remove(layananId);
        return await _saveBookmarks(bookmarked);
      }
    } catch (e) {
      // If anything fails, try to remove locally
      try {
        final bookmarked = await getBookmarkedLayanan();
        bookmarked.remove(layananId);
        return await _saveBookmarks(bookmarked);
      } catch (e2) {
        return false;
      }
    }
  }

  // Toggle bookmark status (with API integration)
  Future<bool> toggleBookmark(int layananId, [String? accessToken]) async {
    final bookmarked = await getBookmarkedLayanan();
    final wasBookmarked = bookmarked.contains(layananId);

    if (kDebugMode) {
      print(
          'Toggling bookmark for layanan $layananId. Was bookmarked: $wasBookmarked');
    }

    if (wasBookmarked) {
      return await removeBookmark(layananId, accessToken);
    } else {
      return await addBookmark(layananId, accessToken);
    }
  }

  // Check if layanan is bookmarked
  Future<bool> isBookmarked(int layananId) async {
    final bookmarked = await getBookmarkedLayanan();
    return bookmarked.contains(layananId);
  }

  // Save bookmarks to SharedPreferences
  Future<bool> _saveBookmarks(Set<int> bookmarked) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bookmarkedJson = jsonEncode(bookmarked.toList());
      return await prefs.setString(
          AppConstants.bookmarkedLayananKey, bookmarkedJson);
    } catch (e) {
      return false;
    }
  }

  // Clear all bookmarks
  Future<bool> clearAllBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(AppConstants.bookmarkedLayananKey);
    } catch (e) {
      return false;
    }
  }

  // Sync bookmarks from API response (layanan with bookmark field)
  Future<void> syncBookmarksFromAPI(List<dynamic> applications) async {
    try {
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

      await _saveBookmarks(bookmarked);
    } catch (e) {
      // If sync fails, continue with local bookmarks
    }
  }
}
