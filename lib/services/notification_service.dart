import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:device_info_plus/device_info_plus.dart';

class NotificationService {
  static const String _baseUrl = 'https://wargaku.surabaya.go.id/api/v1';

  /// Send basic notification
  ///
  /// Parameters:
  /// - [accessToken]: Bearer token for authentication
  /// - [nik]: NIK of the user who will receive the notification
  /// - [title]: Notification title
  /// - [body]: Notification message body
  ///
  /// Returns:
  /// - Map with 'success' boolean and response data
  Future<Map<String, dynamic>> sendNotification({
    required String accessToken,
    required String nik,
    required String title,
    required String body,
  }) async {
    try {
      // Validate required parameters
      if (accessToken.isEmpty) {
        debugPrint('❌ NotificationService: Empty access token');
        return {
          'success': false,
          'message': 'Access token tidak boleh kosong',
        };
      }

      if (nik.isEmpty) {
        debugPrint('❌ NotificationService: Empty NIK');
        return {
          'success': false,
          'message': 'NIK tidak boleh kosong',
        };
      }

      if (title.isEmpty || body.isEmpty) {
        debugPrint('❌ NotificationService: Empty title or body');
        return {
          'success': false,
          'message': 'Title dan body tidak boleh kosong',
        };
      }

      debugPrint('📢 NotificationService: Sending notification');
      debugPrint('   - NIK: $nik');
      debugPrint('   - Title: $title');
      debugPrint('   - Body: $body');
      debugPrint('   - Token: ${accessToken.substring(0, 10)}...');

      const String url = '$_baseUrl/send-notif';

      // Create multipart request as per API specification
      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Add authorization header
      request.headers.addAll({
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/json',
      });

      // Add form fields
      request.fields.addAll({
        'nik': nik,
        'title': title,
        'body': body,
      });

      debugPrint('📤 Sending request to: $url');
      debugPrint('📤 Request fields: ${request.fields}');
      debugPrint('📤 Request headers: ${request.headers}');

      // Send request
      final streamResponse = await request.send();
      final response = await http.Response.fromStream(streamResponse);

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response headers: ${response.headers}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        // Check API response status
        if (data is Map<String, dynamic>) {
          final bool success = data['status'] == true;

          debugPrint('✅ API Response parsed successfully:');
          debugPrint('   - status: ${data['status']}');
          debugPrint('   - message: ${data['message']}');
          debugPrint('   - success: $success');

          return {
            'success': success,
            'message': data['message'] ??
                (success
                    ? 'Notifikasi berhasil dikirim'
                    : 'Gagal mengirim notifikasi'),
            'data': data,
          };
        } else {
          debugPrint('❌ Invalid response format: $data');
          return {
            'success': false,
            'message': 'Format response tidak valid',
            'data': data,
          };
        }
      } else {
        // Handle HTTP error
        String errorMessage =
            'Gagal mengirim notifikasi (${response.statusCode})';

        debugPrint('❌ HTTP Error ${response.statusCode}');
        debugPrint('❌ Error response body: ${response.body}');

        try {
          final errorData = json.decode(response.body);
          if (errorData is Map<String, dynamic> &&
              errorData['message'] != null) {
            errorMessage = errorData['message'];
          }
        } catch (e) {
          debugPrint('❌ Could not parse error response: $e');
        }

        return {
          'success': false,
          'message': errorMessage,
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('❌ NotificationService error: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }

  /// Send notification with additional data for navigation
  ///
  /// Parameters:
  /// - [accessToken]: Bearer token for authentication
  /// - [nik]: NIK of the user who will receive the notification
  /// - [title]: Notification title
  /// - [body]: Notification message body
  /// - [additionalData]: Additional data to include for navigation (keluhan ID, nomor tiket, etc.)
  ///
  /// Returns:
  /// - Map with 'success' boolean and response data
  Future<Map<String, dynamic>> sendNotificationWithData({
    required String accessToken,
    required String nik,
    required String title,
    required String body,
    Map<String, String>? additionalData,
  }) async {
    try {
      // Validate required parameters
      if (accessToken.isEmpty) {
        debugPrint('❌ NotificationService: Empty access token');
        return {
          'success': false,
          'message': 'Access token tidak boleh kosong',
        };
      }

      if (nik.isEmpty) {
        debugPrint('❌ NotificationService: Empty NIK');
        return {
          'success': false,
          'message': 'NIK tidak boleh kosong',
        };
      }

      if (title.isEmpty || body.isEmpty) {
        debugPrint('❌ NotificationService: Empty title or body');
        return {
          'success': false,
          'message': 'Title dan body tidak boleh kosong',
        };
      }

      debugPrint('📢 NotificationService: Sending notification with data');
      debugPrint('   - NIK: $nik');
      debugPrint('   - Title: $title');
      debugPrint('   - Body: $body');
      debugPrint('   - Additional data: $additionalData');
      debugPrint('   - Token: ${accessToken.substring(0, 10)}...');

      const String url = '$_baseUrl/send-notif';

      // Create multipart request as per API specification
      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Add authorization header
      request.headers.addAll({
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/json',
      });

      // Add basic form fields
      request.fields.addAll({
        'nik': nik,
        'title': title,
        'body': body,
      });

      // Add additional data if provided
      if (additionalData != null && additionalData.isNotEmpty) {
        request.fields.addAll(additionalData);
      }

      debugPrint('📤 Sending request to: $url');
      debugPrint('📤 Request fields: ${request.fields}');
      debugPrint('📤 Request headers: ${request.headers}');

      // Send request
      final streamResponse = await request.send();
      final response = await http.Response.fromStream(streamResponse);

      debugPrint('📥 Response status: ${response.statusCode}');
      debugPrint('📥 Response headers: ${response.headers}');
      debugPrint('📥 Response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        // Check API response status
        if (data is Map<String, dynamic>) {
          final bool success = data['status'] == true;

          debugPrint('✅ API Response parsed successfully:');
          debugPrint('   - status: ${data['status']}');
          debugPrint('   - message: ${data['message']}');
          debugPrint('   - success: $success');

          return {
            'success': success,
            'message': data['message'] ??
                (success
                    ? 'Notifikasi berhasil dikirim'
                    : 'Gagal mengirim notifikasi'),
            'data': data,
          };
        } else {
          debugPrint('❌ Invalid response format: $data');
          return {
            'success': false,
            'message': 'Format response tidak valid',
            'data': data,
          };
        }
      } else {
        // Handle HTTP error
        String errorMessage =
            'Gagal mengirim notifikasi (${response.statusCode})';

        debugPrint('❌ HTTP Error ${response.statusCode}');
        debugPrint('❌ Error response body: ${response.body}');

        try {
          final errorData = json.decode(response.body);
          if (errorData is Map<String, dynamic> &&
              errorData['message'] != null) {
            errorMessage = errorData['message'];
          }
        } catch (e) {
          debugPrint('❌ Could not parse error response: $e');
        }

        return {
          'success': false,
          'message': errorMessage,
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('❌ NotificationService error: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }

  /// Send notification when OPD replies to a complaint
  ///
  /// Parameters:
  /// - [accessToken]: Bearer token for authentication
  /// - [userNik]: NIK of the user who made the complaint
  /// - [keluhanId]: ID of the complaint
  /// - [nomorTiket]: Nomor tiket pengaduan (name field)
  /// - [pesanBalasan]: Reply message content (optional, for notification body)
  /// - [opdName]: Name of the OPD that replied (optional)
  ///
  /// Returns:
  /// - Map with 'success' boolean and response data
  Future<Map<String, dynamic>> sendOpdReplyNotification({
    required String accessToken,
    required String userNik,
    required int keluhanId,
    String? nomorTiket,
    String? pesanBalasan,
    String? opdName,
  }) async {
    try {
      // Tentukan nomor tiket yang akan ditampilkan
      final String displayTicket =
          nomorTiket?.isNotEmpty == true ? nomorTiket! : '#$keluhanId';

      debugPrint(
          '💬 Sending OPD reply notification for keluhan $displayTicket to NIK: $userNik');
      debugPrint('   OPD: ${opdName ?? 'OPD'}');

      String title = 'Balasan Dari ${opdName ?? 'OPD'}';
      String body;

      if (pesanBalasan != null && pesanBalasan.isNotEmpty) {
        // Potong pesan jika terlalu panjang untuk notifikasi
        String shortMessage = pesanBalasan;
        if (shortMessage.length > 100) {
          shortMessage = '${shortMessage.substring(0, 97)}...';
        }
        body =
            'Anda mendapat balasan baru untuk pengaduan $displayTicket: "$shortMessage"';
      } else {
        body = 'Anda mendapat balasan baru untuk pengaduan $displayTicket.';
      }

      return await sendNotificationWithData(
        accessToken: accessToken,
        nik: userNik,
        title: title,
        body: body,
        additionalData: {
          'id': keluhanId.toString(), // Keluhan ID
          'name': nomorTiket ?? '', // Nomor tiket
          'type': 'opd_reply',
          'keluhan_id': keluhanId.toString(), // Backward compatibility
          'nomor_tiket': nomorTiket ?? '', // Backward compatibility
        },
      );
    } catch (e) {
      debugPrint('❌ Error sending OPD reply notification: $e');
      return {
        'success': false,
        'message': 'Gagal mengirim notifikasi balasan: $e',
      };
    }
  }

  /// Send notification when complaint status changes
  ///
  /// Parameters:
  /// - [accessToken]: Bearer token for authentication
  /// - [userNik]: NIK of the user who made the complaint
  /// - [keluhanId]: ID of the complaint
  /// - [nomorTiket]: Nomor tiket pengaduan (name field)
  /// - [newStatus]: New status of the complaint
  ///
  /// Returns:
  /// - Map with 'success' boolean and response data
  Future<Map<String, dynamic>> sendStatusChangeNotification({
    required String accessToken,
    required String userNik,
    required int keluhanId,
    String? nomorTiket,
    required String newStatus,
  }) async {
    try {
      // Tentukan nomor tiket yang akan ditampilkan
      final String displayTicket =
          nomorTiket?.isNotEmpty == true ? nomorTiket! : '#$keluhanId';

      debugPrint(
          '🔄 Sending status change notification for keluhan $displayTicket to NIK: $userNik');
      debugPrint('   New status: $newStatus');

      String title = 'Status Pengaduan Diperbarui';
      String body =
          'Status pengaduan $displayTicket telah diubah menjadi: $newStatus';

      // Customize message based on status
      switch (newStatus.toLowerCase()) {
        case 'selesai':
        case 'closed':
        case 'resolved':
          title = 'Pengaduan Selesai';
          body =
              'Pengaduan $displayTicket telah diselesaikan. Terima kasih atas laporan Anda.';
          break;
        case 'diproses':
        case 'in progress':
        case 'processing':
          title = 'Pengaduan Sedang Diproses';
          body = 'Pengaduan $displayTicket sedang ditangani oleh tim terkait.';
          break;
        case 'ditolak':
        case 'rejected':
          title = 'Pengaduan Ditolak';
          body =
              'Pengaduan $displayTicket telah ditolak. Silakan periksa detail untuk informasi lebih lanjut.';
          break;
      }

      return await sendNotificationWithData(
        accessToken: accessToken,
        nik: userNik,
        title: title,
        body: body,
        additionalData: {
          'id': keluhanId.toString(), // Keluhan ID
          'name': nomorTiket ?? '', // Nomor tiket
          'type': 'status_change',
          'keluhan_id': keluhanId.toString(), // Backward compatibility
          'nomor_tiket': nomorTiket ?? '', // Backward compatibility
        },
      );
    } catch (e) {
      debugPrint('❌ Error sending status change notification: $e');
      return {
        'success': false,
        'message': 'Gagal mengirim notifikasi perubahan status: $e',
      };
    }
  }

  /// Test notification functionality
  /// This method can be used to test if notification service is working properly
  Future<Map<String, dynamic>> testNotification({
    required String accessToken,
    required String testNik,
  }) async {
    debugPrint('🧪 Testing notification functionality...');

    return await sendNotificationWithData(
      accessToken: accessToken,
      nik: testNik,
      title: 'Test Notifikasi',
      body:
          'Ini adalah test notifikasi untuk memastikan sistem berfungsi dengan baik',
      additionalData: {
        'id': '999999',
        'name': 'TEST001',
        'type': 'test',
      },
    );
  }

  /// Register FCM token for the user
  ///
  /// Parameters:
  /// - [accessToken]: Bearer token for authentication
  /// - [nik]: NIK of the user to register the FCM token for
  /// - [fcmToken]: FCM token to register (optional, will be retrieved automatically if not provided)
  /// - [deviceName]: Device name (optional, will be generated automatically if not provided)
  ///
  /// Returns:
  /// - Map with 'success' boolean and response data
  Future<Map<String, dynamic>> registerFCMToken({
    required String accessToken,
    required String nik,
    String? fcmToken,
    String? deviceName,
  }) async {
    try {
      debugPrint('📝 NotificationService: Registering FCM token for NIK: $nik');

      if (accessToken.isEmpty) {
        debugPrint('❌ NotificationService: Empty access token');
        return {
          'success': false,
          'message': 'Access token tidak boleh kosong',
        };
      }

      if (nik.isEmpty) {
        debugPrint('❌ NotificationService: Empty NIK');
        return {
          'success': false,
          'message': 'NIK tidak boleh kosong',
        };
      }

      // Get FCM token if not provided
      String finalFcmToken = fcmToken ?? '';
      if (finalFcmToken.isEmpty) {
        try {
          final FirebaseMessaging messaging = FirebaseMessaging.instance;
          finalFcmToken = await messaging.getToken() ?? '';
          debugPrint(
              '📱 Retrieved FCM token: ${finalFcmToken.substring(0, 20)}...');
        } catch (e) {
          debugPrint('❌ Failed to get FCM token: $e');
          return {
            'success': false,
            'message': 'Gagal mendapatkan FCM token',
          };
        }
      }

      if (finalFcmToken.isEmpty) {
        debugPrint('❌ NotificationService: Empty FCM token');
        return {
          'success': false,
          'message': 'FCM token tidak boleh kosong',
        };
      }

      // Get device name if not provided
      String finalDeviceName = deviceName ?? '';
      if (finalDeviceName.isEmpty) {
        try {
          final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
          if (Platform.isAndroid) {
            final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
            finalDeviceName = '${androidInfo.brand} ${androidInfo.model}';
          } else if (Platform.isIOS) {
            final IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
            finalDeviceName = '${iosInfo.name} (${iosInfo.model})';
          } else {
            finalDeviceName = 'Unknown Device';
          }
          debugPrint('📱 Device name: $finalDeviceName');
        } catch (e) {
          debugPrint('❌ Failed to get device info: $e');
          finalDeviceName = 'Unknown Device';
        }
      }

      const String url = '$_baseUrl/insert-fcm';

      // Create multipart request
      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Add authorization header
      request.headers.addAll({
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/json',
      });

      // Add form fields - sesuai requirement: nik, fcm_token, device_name
      request.fields.addAll({
        'nik': nik,
        'fcm_token': finalFcmToken,
        'device_name': finalDeviceName,
      });

      debugPrint('📤 Sending FCM registration request to: $url');
      debugPrint('📤 Request fields:');
      debugPrint('   - nik: $nik');
      debugPrint('   - fcm_token: ${finalFcmToken.substring(0, 20)}...');
      debugPrint('   - device_name: $finalDeviceName');

      // Send request
      final streamResponse = await request.send();
      final response = await http.Response.fromStream(streamResponse);

      debugPrint('📥 FCM registration response status: ${response.statusCode}');
      debugPrint('📥 FCM registration response body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map<String, dynamic>) {
          final bool success = data['status'] == true;

          debugPrint('✅ FCM registration response parsed:');
          debugPrint('   - status: ${data['status']}');
          debugPrint('   - message: ${data['message']}');
          debugPrint('   - success: $success');

          return {
            'success': success,
            'message': data['message'] ??
                (success
                    ? 'FCM token berhasil didaftarkan'
                    : 'Gagal mendaftarkan FCM token'),
            'data': data,
          };
        } else {
          debugPrint('❌ Invalid FCM registration response format: $data');
          return {
            'success': false,
            'message': 'Format response tidak valid',
            'data': data,
          };
        }
      } else {
        // Handle HTTP error
        String errorMessage =
            'Gagal mendaftarkan FCM token (${response.statusCode})';

        debugPrint('❌ FCM registration HTTP Error ${response.statusCode}');
        debugPrint('❌ Error response body: ${response.body}');

        try {
          final errorData = json.decode(response.body);
          if (errorData is Map<String, dynamic> &&
              errorData['message'] != null) {
            errorMessage = errorData['message'];
          }
        } catch (e) {
          debugPrint('❌ Could not parse error response: $e');
        }

        return {
          'success': false,
          'message': errorMessage,
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      debugPrint('❌ FCM registration error: $e');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }
}
