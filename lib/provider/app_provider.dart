import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '/models/app_api.dart';
import '/models/app_categories.dart';

class AppProvider with ChangeNotifier {
  List<AppApi> _appapi = [];
  List<KategoriApp> _kategoriapps = [];
  bool _isLoading = false;
  final List<AppApi> _bookmarkedApps = [];

  List<AppApi> get appapi => _appapi;
  List<KategoriApp> get kategoriapp => _kategoriapps;
  bool get isLoading => _isLoading;
  List<AppApi> get bookmarkedApps => _bookmarkedApps;

  bool isBookmarked(AppApi app) {
    return _bookmarkedApps.any((a) => a.id == app.id);
  }

  void toggleBookmark(AppApi app) {
    final exists = _bookmarkedApps.any((a) => a.id == app.id);
    if (exists) {
      _bookmarkedApps.removeWhere((a) => a.id == app.id);
    } else {
      _bookmarkedApps.add(app);
    }
    notifyListeners();
  }

  Future<void> fetchApp() async {
    _isLoading = true;
    notifyListeners();

    final response = await http.get(
      Uri.parse("https://api-mc.surabaya.go.id/api/wargaku/applications"),
    );
    if (response.statusCode == 200) {
      final List data = json.decode(response.body)['data'];
      _appapi = data.map((e) => AppApi.fromJson(e)).toList();
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchKategoriapps() async {
    final response = await http.get(
      Uri.parse(
        "https://api-mc.surabaya.go.id/api/wargaku/applications/kategori",
      ),
    );
    if (response.statusCode == 200) {
      final List data = json.decode(response.body)['data'];
      _kategoriapps = data.map((e) => KategoriApp.fromJson(e)).toList();
      notifyListeners();
    }
  }
}
