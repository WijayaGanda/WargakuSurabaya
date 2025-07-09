import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/kategori_model.dart';
import '../models/kategori_event_model.dart';
import '../models/application_model.dart';
import '../models/event_model.dart';
import '../models/keluhan_model.dart';
import '../models/keluhan_detail_model.dart';
import '../models/tanggapan_model.dart';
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
}
