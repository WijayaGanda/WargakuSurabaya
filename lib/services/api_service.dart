import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as path;
import 'package:image/image.dart' as img;
import '../models/kategori_model.dart';
import '../models/kategori_event_model.dart';
import '../models/application_model.dart';
import '../models/event_model.dart';
import '../models/keluhan_model.dart';
import '../models/keluhan_detail_model.dart';
import '../models/tanggapan_model.dart';
import '../models/kategori_keluhan_model.dart';
import '../models/keluhan_submission_model.dart';
import '../models/channel_model.dart';
import '../models/wilayah_strategis_model.dart';
import '../models/terms_and_conditions_model.dart';
import '../utils/constants.dart';

class ApiService {
  static const String _baseUrl = AppConstants.baseUrl;
  static const String _keluhanUrl =
      'https://api-mc.surabaya.go.id/api/mediacenter/keluhan';
  static const String _tanggapanUrl =
      'https://api-mc.surabaya.go.id/api/mediacenter/tanggapan';

  // Headers default
  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  // Headers with authorization
  Map<String, String> _headersWithAuth(String accessToken) => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $accessToken',
      };

  // === NEW APP LIST API ===
  Future<Map<String, dynamic>> getAppList([String? accessToken]) async {
    try {
      // If no access token provided, use public API directly
      if (accessToken == null || accessToken.isEmpty) {
        return await _getPublicAppsOnly();
      }

      // If access token provided, use authenticated API
      String url = '${AppConstants.wargakuBaseUrl}/v1/app-list';
      Map<String, String> headers = _headersWithAuth(accessToken);

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map<String, dynamic> &&
            data['status'] == true &&
            data.containsKey('data')) {
          final List<dynamic> categories = data['data'];
          List<KategoriModel> kategoriList = [];
          List<ApplicationModel> applicationsList = [];

          // Parse categories and their applications
          for (var category in categories) {
            // Add category
            kategoriList.add(KategoriModel.fromJson(category));

            // Add applications from this category
            if (category.containsKey('applications') &&
                category['applications'] is List) {
              final List<dynamic> apps = category['applications'];
              for (var app in apps) {
                // Add category ID to application data
                app['application_categories_id'] = category['id'];
                app['name_categories'] = category['name'];
                applicationsList.add(ApplicationModel.fromJson(app));
              }
            }
          }

          return {
            'categories': kategoriList,
            'applications': applicationsList,
          };
        } else {
          throw Exception('Invalid response format');
        }
      } else if (response.statusCode == 401) {
        // If authenticated API fails with 401, fallback to public API
        return await _getPublicAppsOnly();
      } else {
        throw Exception('Failed to load app list: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching app list: $e');
    }
  }

  // Helper method to get public apps only when user is not logged in
  Future<Map<String, dynamic>> _getPublicAppsOnly() async {
    try {
      String url = '${AppConstants.wargakuBaseUrl}/v1/app-list-public';

      final response = await http.post(
        Uri.parse(url),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map<String, dynamic> &&
            data['status'] == true &&
            data.containsKey('data')) {
          final List<dynamic> categories = data['data'];
          List<KategoriModel> kategoriList = [];
          List<ApplicationModel> applicationsList = [];

          // Parse categories and their applications
          for (var category in categories) {
            // Add category
            kategoriList.add(KategoriModel.fromJson(category));

            // Add applications from this category
            if (category.containsKey('applications') &&
                category['applications'] is List) {
              final List<dynamic> apps = category['applications'];
              for (var app in apps) {
                // Add category ID to application data
                app['application_categories_id'] = category['id'];
                app['name_categories'] = category['name'];
                applicationsList.add(ApplicationModel.fromJson(app));
              }
            }
          }

          return {
            'categories': kategoriList,
            'applications': applicationsList,
          };
        } else {
          throw Exception('Invalid response format from public API');
        }
      } else {
        throw Exception(
            'Failed to load public app list: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching public apps: $e');
    }
  }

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

  // === RIWAYAT KELUHAN ===
  Future<KeluhanResponse> getKeluhanHistory(String tokenMedcen) async {
    try {
      debugPrint(
          'Attempting to fetch keluhan history with token: ${tokenMedcen.substring(0, 10)}...');

      // Based on error "Method GET not allowed", use POST method
      // And based on "Undefined array key HTTP_TOKEN", use TOKEN header
      final response = await http.post(
        Uri.parse(_keluhanUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'TOKEN': tokenMedcen,
        },
        body: json.encode({}), // Empty body for POST request
      );

      debugPrint('Response status: ${response.statusCode}');
      debugPrint('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        // Check if the response contains an error
        if (data is Map &&
            data['status'] == false &&
            data.containsKey('error')) {
          throw Exception('API Error: ${data['error']}');
        }

        // Check if the response has the expected structure
        if (data is Map &&
            data.containsKey('status') &&
            data.containsKey('result')) {
          return KeluhanResponse.fromJson(Map<String, dynamic>.from(data));
        } else {
          throw Exception('Unexpected response format: $data');
        }
      } else {
        throw Exception(
            'Failed to load keluhan history: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Detailed error: $e');
      throw Exception('Error fetching keluhan history: $e');
    }
  }

  // === DETAIL KELUHAN ===
  Future<KeluhanDetailResponse> getKeluhanDetail(
      String tokenMedcen, int keluhanId) async {
    try {
      debugPrint(
          'Attempting to fetch detail for keluhan ID: $keluhanId with token: ${tokenMedcen.substring(0, 10)}...');

      // Use the correct API endpoint for keluhan detail
      final response = await http.get(
        Uri.parse('$_keluhanUrl/$keluhanId'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'TOKEN': tokenMedcen,
        },
      );

      debugPrint('Detail Keluhan API Response Status: ${response.statusCode}');
      debugPrint('Detail Keluhan API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        debugPrint('Parsed detail keluhan data type: ${data.runtimeType}');
        debugPrint('Parsed detail keluhan data: $data');

        // Handle the correct API response format
        if (data is Map &&
            data.containsKey('status') &&
            data.containsKey('result')) {
          return KeluhanDetailResponse.fromJson(
              Map<String, dynamic>.from(data));
        }

        throw Exception('Unexpected response format: $data');
      } else {
        throw Exception(
            'Failed to load detail keluhan: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Detailed error: $e');
      throw Exception('Error fetching detail keluhan: $e');
    }
  }

  // === TANGGAPAN/CHAT ===
  Future<TanggapanResponse> getTanggapanChat(
      String tokenMedcen, int keluhanId) async {
    try {
      debugPrint(
          'Attempting to fetch tanggapan for keluhan ID: $keluhanId with token: ${tokenMedcen.substring(0, 10)}...');

      final response = await http.post(
        Uri.parse(_tanggapanUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'TOKEN': tokenMedcen,
        },
        body: json.encode({
          'keluhan_id': keluhanId,
        }),
      );

      debugPrint('Tanggapan API Response Status: ${response.statusCode}');
      debugPrint('Tanggapan API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        debugPrint('Parsed tanggapan data type: ${data.runtimeType}');
        debugPrint('Parsed tanggapan data: $data');

        // Handle tanggapan API response format
        if (data is Map &&
            data.containsKey('status') &&
            data.containsKey('result')) {
          return TanggapanResponse.fromJson(Map<String, dynamic>.from(data));
        }

        throw Exception('Unexpected response format: $data');
      } else {
        throw Exception(
            'Failed to load tanggapan: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('Detailed error: $e');
      throw Exception('Error fetching tanggapan: $e');
    }
  }

  // === CEK NIK ===
  Future<Map<String, dynamic>?> cekNik(String nik) async {
    try {
      final Map<String, dynamic> body = {
        'nik': nik,
      };

      final response = await http.post(
        Uri.parse(
            'https://api-mc.surabaya.go.id/api/mediacenter/cek_kependudukan'),
        headers: _headers,
        body: json.encode(body),
      );

      debugPrint('Cek NIK Response: ${response.statusCode}');
      debugPrint('Cek NIK Body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data['status'] == true && data['data'] != null) {
          return data['data'];
        } else {
          return null; // NIK tidak ditemukan
        }
      } else {
        debugPrint('Failed to check NIK: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      debugPrint('Error checking NIK: $e');
      return null;
    }
  }

  // === REGISTER ===
  Future<Map<String, dynamic>> register({
    required String user, // email
    required String password,
    required String cpassword,
    required String name,
    required String phone,
    required String tanggalLahir,
    required String alamat,
    required String idKecamatanMc, // Kembali ke ID
    required String idKelurahanMc, // Kembali ke ID
    required String nik,
    required String jenisKelamin,
  }) async {
    try {
      final Map<String, dynamic> body = {
        'user': user,
        'password': password,
        'c_password': cpassword,
        'name': name,
        'phone': phone,
        'tanggal_lahir': tanggalLahir,
        'alamat': alamat,
        'kecamatan_id': int.parse(idKecamatanMc), // Ubah ke kecamatan_id
        'kelurahan_id': int.parse(idKelurahanMc), // Ubah ke kelurahan_id
        'nik': nik,
        'jenis_kelamin': jenisKelamin,
      };

      debugPrint('Register request body: ${json.encode(body)}');

      final response = await http.post(
        Uri.parse('https://api-mc.surabaya.go.id/api/mediacenter/register'),
        headers: _headers,
        body: json.encode(body),
      );

      debugPrint('Register Response: ${response.statusCode}');
      debugPrint('Register Body: ${response.body}');

      final dynamic data = json.decode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Cek status dari response body, bukan hanya HTTP status code
        if (data['status'] == true) {
          return {
            'success': true,
            'message': data['message'] ?? 'Registrasi berhasil',
            'data': data['data'],
          };
        } else {
          // Server response 200 tapi status false = error dari API
          return {
            'success': false,
            'message': data['message'] ?? 'Registrasi gagal',
            'errors': data['errors'],
          };
        }
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Registrasi gagal',
          'errors': data['errors'],
        };
      }
    } catch (e) {
      debugPrint('Error during registration: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }

  // === BALAS CHAT KELUHAN ===
  Future<Map<String, dynamic>> balasKeluhan({
    required String tokenMedcen,
    required String tanggapan,
    required int keluhanId,
    String? fotoPath,
  }) async {
    try {
      debugPrint(
          'Starting balasKeluhan API call: tanggapan="$tanggapan", keluhanId=$keluhanId, fotoPath=$fotoPath');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(
            'https://api-mc.surabaya.go.id/api/mediacenter/balas_riwikan'),
      );

      // Headers
      request.headers.addAll({
        'TOKEN': tokenMedcen,
        'Accept': 'application/json',
      });

      debugPrint('Request headers: ${request.headers}');

      // Fields
      request.fields['tanggapan'] = tanggapan;
      request.fields['keluhan_id'] = keluhanId.toString();

      debugPrint('Request fields: ${request.fields}');

      // File upload jika ada
      if (fotoPath != null && fotoPath.isNotEmpty) {
        debugPrint('Adding file: $fotoPath');
        var file = await http.MultipartFile.fromPath('foto', fotoPath);
        request.files.add(file);
        debugPrint('File added to request');
      }

      debugPrint('Sending multipart request...');
      final streamResponse = await request.send();
      final response = await http.Response.fromStream(streamResponse);

      debugPrint('Balas keluhan response status: ${response.statusCode}');
      debugPrint('Balas keluhan response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        return {
          'success': data['status'] == true,
          'message': 'Pesan berhasil dikirim',
          'data': data,
        };
      } else {
        return {
          'success': false,
          'message': 'Gagal mengirim pesan',
        };
      }
    } catch (e) {
      debugPrint('Error balas keluhan: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }

  // Hapus keluhan
  Future<Map<String, dynamic>> hapusKeluhan({
    required String tokenMedcen,
    required int keluhanId,
  }) async {
    const String url =
        'https://api-mc.surabaya.go.id/api/mediacenter/hapus_keluhan';

    try {
      debugPrint('Hapus keluhan API call:');
      debugPrint('URL: $url');
      debugPrint('TOKEN: $tokenMedcen');
      debugPrint('keluhan_id: $keluhanId');

      final request = http.MultipartRequest('POST', Uri.parse(url));

      // Add headers
      request.headers.addAll({
        'TOKEN': tokenMedcen,
      });

      // Add form data
      request.fields['keluhan_id'] = keluhanId.toString();

      debugPrint('Request headers: ${request.headers}');
      debugPrint('Request fields: ${request.fields}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Hapus keluhan response status: ${response.statusCode}');
      debugPrint('Hapus keluhan response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        debugPrint('Parsed hapus keluhan response: $data');

        return {
          'success': data['status'] == true,
          'message': data['message'] ?? 'Keluhan berhasil dihapus',
          'data': data,
        };
      } else {
        return {
          'success': false,
          'message': 'Gagal menghapus keluhan',
        };
      }
    } catch (e) {
      debugPrint('Error hapus keluhan: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }

  // === SELESAIKAN KELUHAN ===
  Future<Map<String, dynamic>> selesaikanKeluhan({
    required String tokenMedcen,
    required int keluhanId,
  }) async {
    const String url =
        'https://api-mc.surabaya.go.id/api/mediacenter/keluhan_selesai';

    try {
      debugPrint('Selesaikan keluhan API call:');
      debugPrint('URL: $url');
      debugPrint('TOKEN: $tokenMedcen');
      debugPrint('id_keluhan: $keluhanId');

      final request = http.MultipartRequest('POST', Uri.parse(url));

      // Add headers
      request.headers.addAll({
        'TOKEN': tokenMedcen,
      });

      // Add form data
      request.fields['id_keluhan'] = keluhanId.toString();

      debugPrint('Request headers: ${request.headers}');
      debugPrint('Request fields: ${request.fields}');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('Selesaikan keluhan response status: ${response.statusCode}');
      debugPrint('Selesaikan keluhan response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        debugPrint('Parsed selesaikan keluhan response: $data');

        return {
          'success': data['status'] == true,
          'message': data['message'] ?? 'Keluhan berhasil diselesaikan',
          'data': data,
        };
      } else {
        return {
          'success': false,
          'message': 'Gagal menyelesaikan keluhan',
        };
      }
    } catch (e) {
      debugPrint('Error selesaikan keluhan: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }

  // === PENGADUAN KELUHAN ENDPOINTS ===

  // Get kategori keluhan
  Future<List<KategoriKeluhanModel>> getKategoriKeluhan(
      String tokenMedcen) async {
    const String url = 'https://api-mc.surabaya.go.id/api/mediacenter/kategori';

    try {
      debugPrint('Fetching kategori keluhan from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $tokenMedcen',
        },
      );

      debugPrint('Kategori keluhan response status: ${response.statusCode}');
      debugPrint('Kategori keluhan response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map && data['status'] == true && data['result'] is List) {
          final List<dynamic> dataList = data['result'];
          // Filter out "Pilih Kategori" option
          final filteredList =
              dataList.where((item) => item['id'] != 0).toList();
          return filteredList
              .map((json) => KategoriKeluhanModel.fromJson({
                    'id': json['id'],
                    'nama_kategori': json['name'],
                  }))
              .toList();
        } else {
          throw Exception('Unexpected response format: $data');
        }
      } else {
        throw Exception(
            'Failed to load kategori keluhan: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching kategori keluhan: $e');
      throw Exception('Error fetching kategori keluhan: $e');
    }
  }

  // Get topik by kategori
  Future<List<TopikKeluhanModel>> getTopikByKategori(
      int kategoriId, String tokenMedcen) async {
    const String url = 'https://api-mc.surabaya.go.id/api/mediacenter/topik';

    try {
      debugPrint('Fetching topik for kategori $kategoriId from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $tokenMedcen',
        },
      );

      debugPrint('Topik response status: ${response.statusCode}');
      debugPrint('Topik response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map && data['status'] == true && data['result'] is List) {
          final List<dynamic> dataList = data['result'];

          List<TopikKeluhanModel> topikList = [];
          for (var json in dataList) {
            try {
              final topik = TopikKeluhanModel.fromJson(json);
              topikList.add(topik);
            } catch (e) {
              debugPrint('❌ Error parsing topik ${json['name']}: $e');
            }
          }

          return topikList;
        } else {
          return []; // Return empty list if no data
        }
      } else {
        throw Exception('Failed to load topik: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching topik: $e');
      throw Exception('Error fetching topik: $e');
    }
  }

  // Get kecamatan
  Future<List<WilayahModel>> getKecamatan(String bearerToken) async {
    const String url =
        'https://wargaku.surabaya.go.id/api/v1/wilayah/kecamatan';

    try {
      debugPrint('Fetching kecamatan from: $url');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $bearerToken',
        },
        body: json.encode({
          'provinsiId': 35,
          'kotaKabupatenId': 78,
        }),
      );

      debugPrint('Kecamatan response status: ${response.statusCode}');
      debugPrint('Kecamatan response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map && data['data'] is List) {
          final List<dynamic> dataList = data['data'];

          List<WilayahModel> kecamatanList = [];
          for (var json in dataList) {
            try {
              final kecamatan = WilayahModel.fromJson(json);
              kecamatanList.add(kecamatan);
            } catch (e) {
              debugPrint(
                  '❌ Error parsing kecamatan ${json['nm_kecamatan']}: $e');
            }
          }

          // Sort kecamatan by name from A to Z
          kecamatanList.sort((a, b) => a.nama.compareTo(b.nama));

          return kecamatanList;
        } else {
          return [];
        }
      } else {
        throw Exception('Failed to load kecamatan: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching kecamatan: $e');
      throw Exception('Error fetching kecamatan: $e');
    }
  }

  // Get kelurahan by kecamatan
  Future<List<WilayahModel>> getKelurahanByKecamatan(
      int kecamatanId, String bearerToken) async {
    const String url =
        'https://wargaku.surabaya.go.id/api/v1/wilayah/kelurahan';

    try {
      debugPrint('Fetching kelurahan for kecamatan $kecamatanId from: $url');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $bearerToken',
        },
        body: json.encode({
          'provinsiId': 35,
          'kotaKabupatenId': 78,
          'kecamatanId': kecamatanId,
        }),
      );

      debugPrint('Kelurahan response status: ${response.statusCode}');
      debugPrint('Kelurahan response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map && data['status'] == true && data['data'] is List) {
          final List<dynamic> dataList = data['data'];

          List<WilayahModel> kelurahanList = [];
          for (var json in dataList) {
            try {
              final kelurahan = WilayahModel.fromJson(json);
              kelurahanList.add(kelurahan);
            } catch (e) {
              debugPrint(
                  '❌ Error parsing kelurahan ${json['nm_kelurahan']}: $e');
            }
          }

          return kelurahanList;
        } else {
          return []; // Return empty list if no data
        }
      } else {
        throw Exception('Failed to load kelurahan: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching kelurahan: $e');
      throw Exception('Error fetching kelurahan: $e');
    }
  }

  // Get instansi
  Future<List<InstansiModel>> getInstansi() async {
    const String url = 'https://api-mc.surabaya.go.id/api/mediacenter/instansi';

    try {
      debugPrint('Fetching instansi from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      debugPrint('Instansi response status: ${response.statusCode}');
      debugPrint('Instansi response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map && data['status'] == true && data['result'] is List) {
          final List<dynamic> dataList = data['result'];
          return dataList
              .map((json) => InstansiModel.fromJson({
                    'id': json['id'],
                    'nama_instansi': json['name'],
                  }))
              .toList();
        } else {
          throw Exception('Unexpected response format: $data');
        }
      } else {
        throw Exception('Failed to load instansi: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching instansi: $e');
      throw Exception('Error fetching instansi: $e');
    }
  }

  // Get channel list for OPD
  Future<List<ChannelModel>> getChannelList() async {
    const String url = 'https://api-mc.surabaya.go.id/api/mediacenter/channel';

    try {
      debugPrint('Fetching channel list from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      debugPrint('Channel response status: ${response.statusCode}');
      debugPrint('Channel response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map && data['status'] == true && data['result'] is List) {
          final List<dynamic> dataList = data['result'];
          // Filter out "Pilih Channel" option
          final filteredList =
              dataList.where((item) => item['id'] != 0).toList();
          return filteredList
              .map((json) => ChannelModel.fromJson(json))
              .toList();
        } else {
          return []; // Return empty list if no data
        }
      } else {
        throw Exception('Failed to load channel: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('Error fetching channel: $e');
      throw Exception('Error fetching channel: $e');
    }
  }

  // Compress image to max 1MB using image library
  Future<String?> _compressImage(String imagePath) async {
    try {
      final file = File(imagePath);
      final fileSize = await file.length();

      debugPrint('Original image size: $fileSize bytes');

      // If already under 1MB (1024 * 1024 = 1048576 bytes), return original
      if (fileSize <= 1048576) {
        debugPrint('Image already under 1MB, using original');
        return imagePath;
      }

      // Read and decode the image
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);

      if (image == null) {
        debugPrint('Failed to decode image, using original');
        return imagePath;
      }

      // Calculate new dimensions to reduce file size
      int quality = 85;
      int maxWidth = 1200;
      int maxHeight = 1200;

      // Resize image if too large
      img.Image resizedImage = image;
      if (image.width > maxWidth || image.height > maxHeight) {
        resizedImage = img.copyResize(
          image,
          width: image.width > image.height ? maxWidth : null,
          height: image.height >= image.width ? maxHeight : null,
        );
        debugPrint(
            'Resized from ${image.width}x${image.height} to ${resizedImage.width}x${resizedImage.height}');
      }

      // Create compressed file path
      final dir = path.dirname(imagePath);
      final fileName = path.basenameWithoutExtension(imagePath);
      final extension = path.extension(imagePath).toLowerCase();
      final compressedPath = path.join(dir, '${fileName}_compressed$extension');

      // Compress and save with quality adjustment
      List<int> compressedBytes;

      if (extension == '.jpg' || extension == '.jpeg') {
        compressedBytes = img.encodeJpg(resizedImage, quality: quality);
      } else if (extension == '.png') {
        compressedBytes = img.encodePng(resizedImage, level: 6);
      } else {
        // Convert to JPEG for other formats
        compressedBytes = img.encodeJpg(resizedImage, quality: quality);
      }

      // If still too large, reduce quality further
      while (compressedBytes.length > 1048576 && quality > 20) {
        quality -= 15;
        debugPrint('Reducing quality to $quality');

        if (extension == '.jpg' || extension == '.jpeg') {
          compressedBytes = img.encodeJpg(resizedImage, quality: quality);
        } else {
          compressedBytes = img.encodeJpg(resizedImage, quality: quality);
        }
      }

      // If still too large, resize further
      if (compressedBytes.length > 1048576) {
        maxWidth = 800;
        maxHeight = 800;
        resizedImage = img.copyResize(
          image,
          width: image.width > image.height ? maxWidth : null,
          height: image.height >= image.width ? maxHeight : null,
        );
        compressedBytes = img.encodeJpg(resizedImage, quality: 60);
        debugPrint(
            'Further resized to ${resizedImage.width}x${resizedImage.height}');
      }

      // Save compressed image
      final compressedFile = File(compressedPath);
      await compressedFile.writeAsBytes(compressedBytes);

      final compressedSize = compressedBytes.length;
      debugPrint('Final compressed image size: $compressedSize bytes');

      if (compressedSize <= 1048576) {
        debugPrint('Successfully compressed image under 1MB');
        return compressedPath;
      } else {
        debugPrint('Warning: Could not compress image under 1MB');
        return compressedPath; // Still try to upload
      }
    } catch (e) {
      debugPrint('Error compressing image: $e');
      // If compression fails, return original
      return imagePath;
    }
  }

  // Submit keluhan
  Future<KeluhanSubmissionResponse> submitKeluhan({
    required String tokenMedcen,
    required KeluhanSubmissionModel keluhan,
    required String fotoPath, // Foto sekarang wajib
  }) async {
    const String url =
        'https://api-mc.surabaya.go.id/api/mediacenter/bikin_keluhan';

    try {
      debugPrint('Submitting keluhan to: $url');
      debugPrint('Keluhan data: ${keluhan.toJson()}');

      // Compress foto terlebih dahulu
      final compressedPath = await _compressImage(fotoPath);
      if (compressedPath == null) {
        throw Exception('Gagal memproses foto');
      }

      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Headers
      request.headers.addAll({
        'TOKEN': tokenMedcen,
        'Accept': 'application/json',
      });

      // Form fields sesuai spesifikasi API
      final kecamatanIdToSend =
          keluhan.kecamatanMedcenId ?? keluhan.kecamatanId;
      final kelurahanIdToSend =
          keluhan.kelurahanMedcenId ?? keluhan.kelurahanId;
      debugPrint(
          '🏘️ Kecamatan ID untuk API: m_kecamatan_id=${keluhan.kecamatanId}, kecamatan_medcen_id=${keluhan.kecamatanMedcenId}, akan kirim: $kecamatanIdToSend');
      debugPrint(
          '🏘️ Kelurahan ID untuk API: id=${keluhan.kelurahanId}, kelurahan_medcen_id=${keluhan.kelurahanMedcenId}, akan kirim: $kelurahanIdToSend');

      request.fields.addAll({
        'kategori_id': keluhan.kategoriId.toString(),
        'topik_id': keluhan.topikId.toString(),
        'instansi_id': keluhan.instansiId.toString(),
        'keluhan': keluhan.keluhan,
        'alamat': keluhan.alamat,
        'latitude': keluhan.latitude,
        'longitude': keluhan.longitude,
        'kecamatan': kecamatanIdToSend.toString(),
        'kelurahan': kelurahanIdToSend.toString(),
      });

      // Add OPD-specific fields if they exist
      if (keluhan.channelId != null) {
        request.fields['channel_id'] = keluhan.channelId.toString();
      }
      if (keluhan.jenisKelamin != null) {
        // Map jenis kelamin to API expected values (lowercase)
        String mappedJenisKelamin;
        if (keluhan.jenisKelamin!.toLowerCase() == 'laki-laki') {
          mappedJenisKelamin = 'laki-laki';
        } else if (keluhan.jenisKelamin!.toLowerCase() == 'perempuan') {
          mappedJenisKelamin = 'perempuan'; // lowercase
        } else {
          mappedJenisKelamin = keluhan.jenisKelamin!.toLowerCase();
        }
        request.fields['jenis_kelamin'] = mappedJenisKelamin;
        debugPrint(
            'Mapping jenis_kelamin: ${keluhan.jenisKelamin} -> $mappedJenisKelamin');
      }
      if (keluhan.socialMedia != null && keluhan.socialMedia!.isNotEmpty) {
        request.fields['social_media'] = keluhan.socialMedia!;
        debugPrint('Adding social_media: ${keluhan.socialMedia}');
      }
      if (keluhan.tanggalPengaduan != null &&
          keluhan.tanggalPengaduan!.isNotEmpty) {
        request.fields['tanggal_keluhan'] = keluhan.tanggalPengaduan!;
        debugPrint('Adding tanggal_keluhan: ${keluhan.tanggalPengaduan}');
      }
      if (keluhan.namaWarga != null && keluhan.namaWarga!.isNotEmpty) {
        request.fields['nama'] = keluhan.namaWarga!; // Simple field name
        debugPrint(
            'Adding nama_warga (multiple attempts): ${keluhan.namaWarga}');
      } else {
        debugPrint(
            'WARNING: nama_warga is null or empty: ${keluhan.namaWarga}');
      }
      if (keluhan.noTelepon != null && keluhan.noTelepon!.isNotEmpty) {
        // Try multiple field names for telepon
        request.fields['nomor_telepon'] =
            keluhan.noTelepon!; // Alternative field
        debugPrint('Adding telepon (multiple attempts): ${keluhan.noTelepon}');
      } else {
        debugPrint('WARNING: noTelepon is null or empty: ${keluhan.noTelepon}');
      }

      debugPrint('OPD Fields being sent:');
      debugPrint('- nama_warga: ${keluhan.namaWarga}');
      debugPrint('- telepon: ${keluhan.noTelepon}');
      debugPrint('- jenis_kelamin: ${keluhan.jenisKelamin}');
      debugPrint('- tanggal_keluhan: ${keluhan.tanggalPengaduan}');
      debugPrint('- social_media: ${keluhan.socialMedia}');
      debugPrint('- channel_id: ${keluhan.channelId}');

      // Add compressed foto (wajib)
      debugPrint('Adding compressed foto: $compressedPath');
      var file = await http.MultipartFile.fromPath('foto', compressedPath);
      request.files.add(file);

      debugPrint('Request headers: ${request.headers}');
      debugPrint('Request fields: ${request.fields}');

      final streamResponse = await request.send();
      final response = await http.Response.fromStream(streamResponse);

      debugPrint('Submit keluhan response status: ${response.statusCode}');
      debugPrint('Submit keluhan response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);
        return KeluhanSubmissionResponse.fromJson(data);
      } else {
        return KeluhanSubmissionResponse(
          status: false,
          message: 'Gagal mengirim keluhan: ${response.statusCode}',
        );
      }
    } catch (e) {
      debugPrint('Error submitting keluhan: $e');
      return KeluhanSubmissionResponse(
        status: false,
        message: 'Terjadi kesalahan: $e',
      );
    }
  }

  // === WILAYAH STRATEGIS API ===
  Future<List<WilayahStrategisModel>> getWilayahStrategis() async {
    try {
      String url = '${AppConstants.wargakuBaseUrl}/v1/wilayah/strategis';

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        if (jsonResponse['status'] == true && jsonResponse['data'] != null) {
          final List<dynamic> dataList = jsonResponse['data'];
          return dataList
              .map((json) => WilayahStrategisModel.fromJson(json))
              .toList();
        } else {
          debugPrint('API returned error: ${jsonResponse['message']}');
          return [];
        }
      } else {
        debugPrint('Failed to load wilayah strategis: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      debugPrint('Error fetching wilayah strategis: $e');
      return [];
    }
  }

  // === SET BOOKMARK API ===
  Future<Map<String, dynamic>> setBookmark(
      String accessToken, int applicationId) async {
    try {
      String url = '${AppConstants.wargakuBaseUrl}/v1/set-bookmark';

      debugPrint('Setting bookmark for application ID: $applicationId');
      debugPrint('Using access token: ${accessToken.substring(0, 10)}...');

      final response = await http.post(
        Uri.parse(url),
        headers: _headersWithAuth(accessToken),
        body: json.encode({
          'application_id': applicationId,
        }),
      );

      debugPrint('Set bookmark response status: ${response.statusCode}');
      debugPrint('Set bookmark response body: ${response.body}');

      final Map<String, dynamic> jsonResponse = json.decode(response.body);

      if (response.statusCode == 200) {
        debugPrint(
            'Bookmark API success: ${jsonResponse['message'] ?? 'No message'}');
        return {
          'success': true,
          'data': jsonResponse,
        };
      } else {
        debugPrint(
            'Bookmark API failed: ${jsonResponse['message'] ?? 'No message'}');
        return {
          'success': false,
          'message': jsonResponse['message'] ?? 'Failed to set bookmark',
        };
      }
    } catch (e) {
      debugPrint('Error setting bookmark: $e');
      return {
        'success': false,
        'message': 'Error setting bookmark: $e',
      };
    }
  }

  // === TERMS AND CONDITIONS API ===

  /// Fetch Terms and Conditions
  ///
  /// This method fetches the latest terms and conditions from the server.
  /// Uses the same endpoint as privacy policy with id_m_tampilan parameter.
  Future<TermsAndConditionsResponse> getTermsAndConditions({
    String? accessToken,
    String idMTampilan = '1', // Default value for terms and conditions
  }) async {
    try {
      String baseUrl = '${AppConstants.wargakuBaseUrl}/v1/kebijakan-privasi';

      debugPrint('🔍 Fetching Terms and Conditions from: $baseUrl');
      debugPrint('🔍 Using id_m_tampilan: $idMTampilan');

      // Prepare headers
      Map<String, String> headers =
          accessToken != null ? _headersWithAuth(accessToken) : _headers;

      // Build URL with query parameter (as per Postman params)
      final uri = Uri.parse(baseUrl).replace(queryParameters: {
        'id_m_tampilan': idMTampilan,
      });

      debugPrint('🔍 Final URL with parameters: $uri');

      final response = await http.get(
        uri,
        headers: headers,
      );

      debugPrint(
          '📥 Terms and Conditions response status: ${response.statusCode}');
      debugPrint('📥 Terms and Conditions response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        debugPrint('✅ Terms and Conditions fetched successfully');
        debugPrint(
            '📄 Content type: ${jsonResponse['data']?['jenis_tampilan']}');
        debugPrint(
            '📄 Content title: ${jsonResponse['data']?['judul_tampilan']}');
        debugPrint(
            '📄 Content length: ${jsonResponse['data']?['isi_tampilan']?.length ?? 0} characters');

        return TermsAndConditionsResponse.fromJson(jsonResponse);
      } else {
        debugPrint(
            '❌ Terms and Conditions fetch failed with status: ${response.statusCode}');
        return TermsAndConditionsResponse(
          success: false,
          message:
              'Failed to fetch terms and conditions (${response.statusCode})',
        );
      }
    } catch (e) {
      debugPrint('❌ Error fetching Terms and Conditions: $e');
      return TermsAndConditionsResponse(
        success: false,
        message: 'Error fetching terms and conditions: $e',
      );
    }
  }

  /// Fetch Terms and Conditions with Authentication
  ///
  /// Use this method if your API requires authentication to access terms and conditions.
  Future<TermsAndConditionsResponse> getTermsAndConditionsWithAuth(
    String accessToken, {
    String idMTampilan = '1',
  }) async {
    try {
      String baseUrl = '${AppConstants.wargakuBaseUrl}/v1/kebijakan-privasi';

      debugPrint(
          '🔍 Fetching Terms and Conditions (authenticated) from: $baseUrl');
      debugPrint('🔍 Using id_m_tampilan: $idMTampilan');

      // Build URL with query parameter
      final uri = Uri.parse(baseUrl).replace(queryParameters: {
        'id_m_tampilan': idMTampilan,
      });

      debugPrint('🔍 Final authenticated URL with parameters: $uri');

      final response = await http.get(
        uri,
        headers: _headersWithAuth(accessToken),
      );

      debugPrint(
          '📥 Terms and Conditions (auth) response status: ${response.statusCode}');
      debugPrint(
          '📥 Terms and Conditions (auth) response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        debugPrint('✅ Terms and Conditions (auth) fetched successfully');
        debugPrint(
            '📄 Content type: ${jsonResponse['data']?['jenis_tampilan']}');
        debugPrint(
            '📄 Content title: ${jsonResponse['data']?['judul_tampilan']}');

        return TermsAndConditionsResponse.fromJson(jsonResponse);
      } else {
        debugPrint(
            '❌ Terms and Conditions (auth) fetch failed with status: ${response.statusCode}');
        return TermsAndConditionsResponse(
          success: false,
          message:
              'Failed to fetch terms and conditions (${response.statusCode})',
        );
      }
    } catch (e) {
      debugPrint('❌ Error fetching Terms and Conditions (auth): $e');
      return TermsAndConditionsResponse(
        success: false,
        message: 'Error fetching terms and conditions: $e',
      );
    }
  }

  /// Get Terms and Conditions by Version
  ///
  /// Fetch specific version of terms and conditions.
  Future<TermsAndConditionsResponse> getTermsAndConditionsByVersion(
      String version) async {
    try {
      // Using the versioned terms and conditions endpoint
      String url =
          '${AppConstants.wargakuBaseUrl}/v1/terms-and-conditions/$version';

      debugPrint('Fetching Terms and Conditions version $version from: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: _headers,
      );

      debugPrint(
          'Terms and Conditions (version) response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);
        return TermsAndConditionsResponse.fromJson(jsonResponse);
      } else {
        return TermsAndConditionsResponse(
          success: false,
          message:
              'Failed to fetch terms and conditions version $version (${response.statusCode})',
        );
      }
    } catch (e) {
      debugPrint('Error fetching Terms and Conditions by version: $e');
      return TermsAndConditionsResponse(
        success: false,
        message: 'Error fetching terms and conditions by version: $e',
      );
    }
  }

  /// Get Privacy Policy
  ///
  /// Fetch privacy policy with specific display parameter.
  /// [idMTampilan] - Display ID parameter sent as query parameter
  Future<TermsAndConditionsResponse> getPrivacyPolicy({
    String? accessToken,
    String idMTampilan = '1', // Default value, can be overridden
  }) async {
    try {
      String baseUrl = '${AppConstants.wargakuBaseUrl}/v1/kebijakan-privasi';

      debugPrint('🔍 Fetching Privacy Policy from: $baseUrl');
      debugPrint('🔍 Using id_m_tampilan: $idMTampilan');

      // Prepare headers
      Map<String, String> headers =
          accessToken != null ? _headersWithAuth(accessToken) : _headers;

      // Build URL with query parameter (as per Postman params)
      final uri = Uri.parse(baseUrl).replace(queryParameters: {
        'id_m_tampilan': idMTampilan,
      });

      debugPrint('🔍 Final URL with parameters: $uri');

      final response = await http.get(
        uri,
        headers: headers,
      );

      debugPrint('📥 Privacy Policy response status: ${response.statusCode}');
      debugPrint('📥 Privacy Policy response body: ${response.body}');

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonResponse = json.decode(response.body);

        debugPrint('✅ Privacy Policy fetched successfully');
        debugPrint(
            '📄 Content type: ${jsonResponse['data']?['jenis_tampilan']}');
        debugPrint(
            '📄 Content title: ${jsonResponse['data']?['judul_tampilan']}');
        debugPrint(
            '📄 Content length: ${jsonResponse['data']?['isi_tampilan']?.length ?? 0} characters');

        return TermsAndConditionsResponse.fromJson(jsonResponse);
      } else {
        debugPrint(
            '❌ Privacy Policy fetch failed with status: ${response.statusCode}');
        return TermsAndConditionsResponse(
          success: false,
          message: 'Failed to fetch privacy policy (${response.statusCode})',
        );
      }
    } catch (e) {
      debugPrint('❌ Error fetching Privacy Policy: $e');
      return TermsAndConditionsResponse(
        success: false,
        message: 'Error fetching privacy policy: $e',
      );
    }
  }

  /// Get Dynamic Privacy Policy Display ID
  ///
  /// This method can be used to fetch the current id_m_tampilan from backend
  /// For now it returns default value, but can be modified to call backend API
  Future<String> getPrivacyPolicyDisplayId() async {
    try {
      // Note: API endpoint not yet implemented on backend
      // When backend provides this endpoint, uncomment and modify the following:
      // String url = '${AppConstants.wargakuBaseUrl}/v1/privacy-policy-config';
      // final response = await http.get(Uri.parse(url), headers: _headers);
      // if (response.statusCode == 200) {
      //   final data = json.decode(response.body);
      //   return data['id_m_tampilan']?.toString() ?? '1';
      // }

      // For now, return default value
      // Backend can later provide this value dynamically
      return '1';
    } catch (e) {
      debugPrint('Error fetching privacy policy display ID: $e');
      return '1'; // Fallback to default
    }
  }
}
