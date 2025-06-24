import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UserProvider extends ChangeNotifier {
  List<dynamic> _users = [];
  bool _isLoading = true;

  List<dynamic> get users => _users;
  bool get isLoading => _isLoading;

  Future<void> fetchUsers() async {
    try {
      final response = await http.get(
        Uri.parse('https://jsonplaceholder.typicode.com/users'),
      );

      if (response.statusCode == 200) {
        _users = jsonDecode(response.body);
      } else {
        _users = [];
        throw Exception('Gagal memuat data');
      }
    } catch (e) {
      debugPrint("Error: $e");
    } finally {
      _isLoading = false;
      notifyListeners(); // Pemberitahuan ke semua widget yang mendengarkan
    }
  }
}
