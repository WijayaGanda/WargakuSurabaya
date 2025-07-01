import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../utils/constants.dart';

class BookmarkService {
  static BookmarkService? _instance;
  static BookmarkService get instance => _instance ??= BookmarkService._();
  
  BookmarkService._();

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

  // Add layanan to bookmark
  Future<bool> addBookmark(int layananId) async {
    try {
      final bookmarked = await getBookmarkedLayanan();
      bookmarked.add(layananId);
      return await _saveBookmarks(bookmarked);
    } catch (e) {
      return false;
    }
  }

  // Remove layanan from bookmark
  Future<bool> removeBookmark(int layananId) async {
    try {
      final bookmarked = await getBookmarkedLayanan();
      bookmarked.remove(layananId);
      return await _saveBookmarks(bookmarked);
    } catch (e) {
      return false;
    }
  }

  // Toggle bookmark status
  Future<bool> toggleBookmark(int layananId) async {
    final bookmarked = await getBookmarkedLayanan();
    if (bookmarked.contains(layananId)) {
      return await removeBookmark(layananId);
    } else {
      return await addBookmark(layananId);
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
      return await prefs.setString(AppConstants.bookmarkedLayananKey, bookmarkedJson);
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
}
