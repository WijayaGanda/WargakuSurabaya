import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/kategori_model.dart';
import '../models/kategori_event_model.dart';
import '../models/application_model.dart';
import '../models/event_model.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class ApiService {
  static const String _baseUrl = AppConstants.baseUrl;

  // Headers default
  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // Headers dengan token untuk authenticated requests

  // === KATEGORI APPLICATIONS ===
  Future<List<KategoriModel>> getKategoriApplications({
    int? id,
    String? urutan,
  }) async {
    try {
      String url = '$_baseUrl${AppConstants.kategoriApplicationsEndpoint}';

      // Build query parameters
      Map<String, String> queryParams = {};
      if (id != null) queryParams['id'] = id.toString();
      if (urutan != null) queryParams['urutan'] = urutan;

      if (queryParams.isNotEmpty) {
        url += '?${Uri(queryParameters: queryParams).query}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        // Handle different response formats
        List<dynamic> kategoriList = [];
        if (data is Map<String, dynamic> && data.containsKey('data')) {
          final dataValue = data['data'];
          if (dataValue is List) {
            kategoriList = dataValue;
          }
        } else if (data is List) {
          kategoriList = data;
        }

        return kategoriList
            .map((json) => KategoriModel.fromJson(json))
            .toList();
      } else {
        throw Exception(
            'Failed to load kategori applications: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching kategori applications: $e');
    }
  }

  // === APPLICATIONS ===
  Future<List<ApplicationModel>> getApplications({
    int? applicationCategoriesId,
    String? nameCategories,
    String? nameApplications,
    String? visibility,
    String? urutan,
  }) async {
    try {
      String url = '$_baseUrl${AppConstants.applicationsEndpoint}';

      // Build query parameters
      Map<String, String> queryParams = {};
      if (applicationCategoriesId != null) {
        queryParams['application_categories_id'] =
            applicationCategoriesId.toString();
      }
      if (nameCategories != null) {
        queryParams['name_categories'] = nameCategories;
      }
      if (nameApplications != null) {
        queryParams['name_applications'] = nameApplications;
      }
      if (visibility != null) {
        queryParams['visibility'] = visibility;
      }
      if (urutan != null) {
        queryParams['urutan'] = urutan;
      }

      if (queryParams.isNotEmpty) {
        url += '?${Uri(queryParameters: queryParams).query}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        // Handle different response formats
        List<dynamic> applicationsList = [];
        if (data is Map<String, dynamic> && data.containsKey('data')) {
          final dataValue = data['data'];
          if (dataValue is List) {
            applicationsList = dataValue;
          }
        } else if (data is List) {
          applicationsList = data;
        }

        return applicationsList
            .map((json) => ApplicationModel.fromJson(json))
            .toList();
      } else {
        throw Exception('Failed to load applications: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching applications: $e');
    }
  }

  // === EVENTS/AGENDA ===
  Future<List<Event>> getEvents({
    int? bulan,
    int? tahun,
    String? agenda,
    String? kategori,
    String? urutan,
  }) async {
    try {
      String url = '$_baseUrl${AppConstants.eventsEndpoint}';

      // Build query parameters
      Map<String, String> queryParams = {};
      if (bulan != null) queryParams['bulan'] = bulan.toString();
      if (tahun != null) queryParams['tahun'] = tahun.toString();
      if (agenda != null) queryParams['agenda'] = agenda;
      if (kategori != null) queryParams['kategori'] = kategori;
      if (urutan != null) queryParams['urutan'] = urutan;

      // Default agenda to 'agenda_indonesia' if not specified
      if (agenda == null) queryParams['agenda'] = 'agenda_indonesia';

      if (queryParams.isNotEmpty) {
        url += '?${Uri(queryParameters: queryParams).query}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        // Handle different response formats
        List<dynamic> eventsList = [];
        if (data is Map<String, dynamic> && data.containsKey('data')) {
          final dataValue = data['data'];
          if (dataValue is List) {
            eventsList = dataValue;
          }
        } else if (data is List) {
          eventsList = data;
        }

        return eventsList.map((json) => Event.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load events: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching events: $e');
    }
  }

  // === KATEGORI EVENTS ===
  Future<List<Kategori>> getKategoriEvents({
    int? idCategoryEvent,
  }) async {
    try {
      String url = '$_baseUrl${AppConstants.kategoriEventsEndpoint}';

      // Build query parameters
      Map<String, String> queryParams = {};
      if (idCategoryEvent != null) {
        queryParams['id_category_event'] = idCategoryEvent.toString();
      }

      if (queryParams.isNotEmpty) {
        url += '?${Uri(queryParameters: queryParams).query}';
      }

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        // Handle different response formats
        List<dynamic> kategoriList = [];
        if (data is Map<String, dynamic> && data.containsKey('data')) {
          final dataValue = data['data'];
          if (dataValue is List) {
            kategoriList = dataValue;
          }
        } else if (data is List) {
          kategoriList = data;
        }

        return kategoriList.map((json) => Kategori.fromJson(json)).toList();
      } else {
        throw Exception(
            'Failed to load kategori events: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching kategori events: $e');
    }
  }

  // === DUMMY LOGIN ===
  Future<Map<String, dynamic>> login(String nikOrEmail, String password) async {
    try {
      // Simulate API delay
      await Future.delayed(const Duration(seconds: 2));

      // Check dummy credentials
      if (nikOrEmail == AppConstants.dummyNik &&
          password == AppConstants.dummyPassword) {
        // Return dummy success response
        return {
          'success': true,
          'token': 'dummy_bearer_token_12345',
          'user': {
            'nik': AppConstants.dummyNik,
            'nama': 'Admin Warga Surabaya',
            'email': 'admin@surabaya.go.id',
            'nomor_telepon': '081234567890',
            'jenis_kelamin': 'Laki-laki',
            'kecamatan': 'Gubeng',
            'kelurahan': 'Gubeng',
            'alamat': 'Jl. Tunjungan No. 1, Surabaya',
          },
        };
      } else {
        return {
          'success': false,
          'message': AppConstants.loginFailedMessage,
        };
      }
    } catch (e) {
      throw Exception('Error during login: $e');
    }
  }

  // === USER PROFILE ===
  Future<UserModel> getUserProfile(String token) async {
    try {
      // Untuk sekarang return dummy data
      await Future.delayed(const Duration(seconds: 1));

      return UserModel.fromJson({
        'nik': AppConstants.dummyNik,
        'nama': 'Admin Warga Surabaya',
        'email': 'admin@surabaya.go.id',
        'nomor_telepon': '081234567890',
        'jenis_kelamin': 'Laki-laki',
        'kecamatan': 'Gubeng',
        'kelurahan': 'Gubeng',
        'alamat': 'Jl. Tunjungan No. 1, Surabaya',
      });
    } catch (e) {
      throw Exception('Error fetching user profile: $e');
    }
  }

  // === UPDATE USER PROFILE ===
  Future<bool> updateUserProfile(
      String token, Map<String, dynamic> userData) async {
    try {
      // Simulate API delay
      await Future.delayed(const Duration(seconds: 1));

      // For now, always return success
      return true;
    } catch (e) {
      throw Exception('Error updating user profile: $e');
    }
  }
}
