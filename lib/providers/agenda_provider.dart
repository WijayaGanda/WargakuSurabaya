import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:wargakuv3/utils/constants.dart';
import '/models/event_model.dart';
import '/models/kategori_event_model.dart';

class AgendaProvider with ChangeNotifier {
  List<Event> _events = [];
  List<Kategori> _kategories = [];
  bool _isLoading = false;

  List<Event> get events => _events;
  List<Kategori> get kategories => _kategories;
  bool get isLoading => _isLoading;

  Future<void> fetchEvents({bool isRefresh = false}) async {
    if (isRefresh) {
      _events = []; // KOSONGKAN data saat refresh
    }

    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse("${AppConstants.medCenBaseUrl}/wargaku/events"),
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body)['data'];
        _events = data.map((e) => Event.fromJson(e)).toList();
      }
    } catch (e) {
      // Optional: Handle error
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchKategories() async {
    final response = await http.get(
      Uri.parse("${AppConstants.medCenBaseUrl}/wargaku/events/kategori"),
    );
    if (response.statusCode == 200) {
      final List data = json.decode(response.body)['data'];
      _kategories = data.map((e) => Kategori.fromJson(e)).toList();
      notifyListeners();
    }
  }
}
