import 'package:flutter/foundation.dart';
import '../main.dart';

/// Service untuk menangani navigasi berdasarkan notifikasi
class NotificationNavigationService {
  /// Navigasi berdasarkan konten notifikasi
  ///
  /// Jika notifikasi mengandung nomor tiket atau keluhan ID,
  /// akan diarahkan ke halaman riwayat pengaduan.
  /// Jika tidak, hanya akan membuka aplikasi di halaman utama.
  static void handleNotificationNavigation(Map<String, dynamic> data) {
    try {
      debugPrint('🔔 === NOTIFICATION NAVIGATION HANDLER ===');
      debugPrint('🔔 Notification data: $data');
      debugPrint('🔔 Data keys: ${data.keys.toList()}');
      debugPrint('🔔 Data values: ${data.values.toList()}');

      // Cek apakah ada nomor tiket atau keluhan ID dalam notifikasi
      final bool hasTicketInfo = _hasTicketInformation(data);

      debugPrint('🔔 Has ticket/complaint info: $hasTicketInfo');

      // Log navigator state
      final navigator = navigatorKey.currentState;
      debugPrint('🔔 Navigator available: ${navigator != null}');
      debugPrint('🔔 Navigator context: ${navigator?.context}');

      // Jika navigator belum ready, tunggu sebentar lalu coba lagi
      if (navigator == null || navigator.context.mounted == false) {
        debugPrint('🔔 ⏳ Navigator not ready, retrying in 1 second...');
        Future.delayed(const Duration(seconds: 1), () {
          _retryNavigation(data, hasTicketInfo, 1);
        });
        return;
      }

      if (hasTicketInfo) {
        // Ada nomor tiket/keluhan ID - arahkan ke halaman riwayat pengaduan
        debugPrint('🔔 ➡️ Routing to complaint history');
        _navigateToComplaintHistory();
      } else {
        // Tidak ada nomor tiket/keluhan ID - hanya buka aplikasi
        debugPrint('🔔 ➡️ Routing to main app');
        _navigateToMainApp();
      }

      debugPrint('🔔 =======================================');
    } catch (e) {
      debugPrint('❌ Error in notification navigation: $e');
      debugPrint('❌ Stack trace: ${StackTrace.current}');
      // Fallback: buka aplikasi utama
      _navigateToMainApp();
    }
  }

  /// Retry navigasi jika navigator belum ready
  static void _retryNavigation(
      Map<String, dynamic> data, bool hasTicketInfo, int attempt) {
    const maxAttempts = 5;

    debugPrint('🔔 ⏳ Retry navigation attempt $attempt/$maxAttempts');

    final navigator = navigatorKey.currentState;
    if (navigator != null && navigator.context.mounted) {
      debugPrint('🔔 ✅ Navigator ready on attempt $attempt');

      if (hasTicketInfo) {
        _navigateToComplaintHistory();
      } else {
        _navigateToMainApp();
      }
      return;
    }

    if (attempt < maxAttempts) {
      debugPrint(
          '🔔 ⏳ Navigator still not ready, retrying in ${attempt + 1} seconds...');
      Future.delayed(Duration(seconds: attempt + 1), () {
        _retryNavigation(data, hasTicketInfo, attempt + 1);
      });
    } else {
      debugPrint('🔔 ❌ Max retry attempts reached, giving up navigation');
    }
  }

  /// Cek apakah notifikasi mengandung informasi tiket atau keluhan
  static bool _hasTicketInformation(Map<String, dynamic> data) {
    debugPrint('🎫 === CHECKING TICKET INFORMATION ===');

    // Cek berbagai kemungkinan field yang mengandung informasi tiket/keluhan
    // Berdasarkan KeluhanDetailModel: id untuk keluhan ID, name untuk nomor tiket
    final possibleFields = [
      'id', // Keluhan ID dari model
      'name', // Nomor tiket dari model
      'keluhan_id', // Alternatif keluhan ID
      'keluhanId',
      'nomor_tiket', // Alternatif nomor tiket
      'nomorTiket',
      'ticket_number',
      'complaint_id',
      'tiket_id',
      'id_keluhan'
    ];

    debugPrint('🎫 Checking fields: $possibleFields');

    for (String field in possibleFields) {
      final value = data[field];
      debugPrint('🎫 Field "$field": $value');
      if (value != null && value.toString().trim().isNotEmpty) {
        debugPrint('🎫 ✅ Found ticket info in field "$field": $value');
        return true;
      }
    }

    // Cek di dalam body atau title notifikasi apakah ada pola nomor tiket
    final title = data['title'] ?? data['judul'] ?? '';
    final body = data['body'] ?? data['pesan'] ?? data['message'] ?? '';
    final content = '$title $body'.toLowerCase();

    debugPrint('🎫 Content to analyze: "$content"');

    // Pattern untuk mendeteksi nomor tiket dalam teks
    final ticketPatterns = [
      RegExp(r'#\d+'), // Pattern #123
      RegExp(
          r'tiket\s*:?\s*[^\s]+'), // Pattern "tiket: ABC123" atau "tiket ABC123"
      RegExp(
          r'keluhan\s*:?\s*[^\s]+'), // Pattern "keluhan: ABC123" atau "keluhan ABC123"
      RegExp(
          r'pengaduan\s*:?\s*[^\s]+'), // Pattern "pengaduan: ABC123" atau "pengaduan ABC123"
      RegExp(
          r'\b\d{6,}\b'), // Pattern angka 6 digit atau lebih (kemungkinan ID)
      RegExp(r'\b[A-Z]{2,}\d+\b'), // Pattern seperti WRG123, KLH456, dll
    ];

    for (RegExp pattern in ticketPatterns) {
      debugPrint('🎫 Testing pattern: ${pattern.pattern}');
      if (pattern.hasMatch(content)) {
        final match = pattern.firstMatch(content);
        debugPrint(
            '🎫 ✅ Found ticket pattern in content: "${match?.group(0)}"');
        return true;
      }
    }

    debugPrint('🎫 ❌ No ticket information found');
    debugPrint('🎫 ================================');
    return false;
  }

  /// Navigasi ke halaman riwayat pengaduan
  static void _navigateToComplaintHistory() {
    debugPrint('🏃 === NAVIGATING TO COMPLAINT HISTORY ===');

    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      debugPrint('❌ Navigator not available - cannot navigate');
      return;
    }

    if (!navigator.context.mounted) {
      debugPrint('❌ Navigator context not mounted - cannot navigate');
      return;
    }

    debugPrint('🏃 Navigator available: ${navigator.runtimeType}');
    debugPrint(
        '🏃 Current route: ${navigator.context.mounted ? "mounted" : "not mounted"}');

    try {
      // Navigasi ke MainScreen dengan halaman riwayat pengaduan
      debugPrint(
          '🏃 Executing pushNamedAndRemoveUntil to "/" with riwayat_pengaduan');

      navigator.pushNamedAndRemoveUntil(
        '/',
        (route) => false,
        arguments: {'initialPage': 'riwayat_pengaduan'},
      );

      debugPrint('✅ Successfully navigated to complaint history');
      debugPrint('🏃 ====================================');
    } catch (e) {
      debugPrint('❌ Error navigating to complaint history: $e');
      debugPrint('❌ Stack trace: ${StackTrace.current}');
      // Fallback: buka aplikasi utama dengan delay
      Future.delayed(const Duration(milliseconds: 500), () {
        _navigateToMainApp();
      });
    }
  }

  /// Navigasi ke aplikasi utama (halaman default)
  static void _navigateToMainApp() {
    debugPrint('🏃 === NAVIGATING TO MAIN APP ===');

    final navigator = navigatorKey.currentState;
    if (navigator == null) {
      debugPrint('❌ Navigator not available - cannot navigate');
      return;
    }

    if (!navigator.context.mounted) {
      debugPrint('❌ Navigator context not mounted - cannot navigate');
      return;
    }

    debugPrint('🏃 Navigator available: ${navigator.runtimeType}');

    try {
      // Navigasi ke MainScreen tanpa parameter khusus (halaman default)
      debugPrint('🏃 Executing pushNamedAndRemoveUntil to "/" (default)');

      navigator.pushNamedAndRemoveUntil(
        '/',
        (route) => false,
      );

      debugPrint('✅ Successfully navigated to main app');
      debugPrint('🏃 =============================');
    } catch (e) {
      debugPrint('❌ Error navigating to main app: $e');
      debugPrint('❌ Stack trace: ${StackTrace.current}');
    }
  }

  /// Helper method untuk testing navigasi
  static void testNavigation() {
    debugPrint('🧪 Testing notification navigation...');

    // Test dengan data yang mengandung keluhan ID (field 'id' dari model)
    final testDataWithTicket = {
      'id': '12345', // Keluhan ID dari model
      'name': 'WRG240822001', // Nomor tiket dari model
      'title': 'Status Pengaduan Diperbarui',
      'body': 'Status pengaduan WRG240822001 telah diubah'
    };

    // Test dengan data tanpa informasi tiket
    final testDataWithoutTicket = {
      'title': 'Informasi Umum',
      'body': 'Anda memiliki notifikasi baru'
    };

    debugPrint('🧪 Test 1: With ticket data (id & name fields)');
    handleNotificationNavigation(testDataWithTicket);

    // Delay sebelum test kedua
    Future.delayed(const Duration(seconds: 2), () {
      debugPrint('🧪 Test 2: Without ticket data');
      handleNotificationNavigation(testDataWithoutTicket);
    });
  }

  /// Test dengan data notifikasi yang umum diterima
  static void testWithRealNotificationData() {
    debugPrint('🧪 Testing with real notification patterns...');

    // Pattern 1: FCM dengan id (keluhan ID dari model)
    final pattern1 = {
      'type': 'status_change',
      'id': '67890', // Keluhan ID dari model
      'title': 'Status Pengaduan Diperbarui',
      'body': 'Status pengaduan Anda telah diubah menjadi: Dalam Proses'
    };

    // Pattern 2: FCM dengan name (nomor tiket dari model)
    final pattern2 = {
      'type': 'opd_reply',
      'name': 'WRG240822001', // Nomor tiket dari model
      'title': 'Balasan OPD',
      'body': 'Anda mendapat balasan untuk pengaduan WRG240822001'
    };

    // Pattern 3: Notifikasi dengan nomor tiket di body (pattern lama)
    final pattern3 = {
      'title': 'Balasan OPD',
      'body':
          'Anda mendapat balasan untuk pengaduan #12345: Terima kasih atas laporannya'
    };

    // Pattern 4: Notifikasi umum tanpa tiket
    final pattern4 = {
      'title': 'Informasi Layanan',
      'body': 'Layanan pemeliharaan sistem akan dilakukan pada malam hari'
    };

    debugPrint('🧪 Testing Pattern 1 (with id - keluhan ID)');
    handleNotificationNavigation(pattern1);

    Future.delayed(const Duration(seconds: 1), () {
      debugPrint('🧪 Testing Pattern 2 (with name - nomor tiket)');
      handleNotificationNavigation(pattern2);
    });

    Future.delayed(const Duration(seconds: 2), () {
      debugPrint('🧪 Testing Pattern 3 (with ticket in body)');
      handleNotificationNavigation(pattern3);
    });

    Future.delayed(const Duration(seconds: 3), () {
      debugPrint('🧪 Testing Pattern 4 (no ticket info)');
      handleNotificationNavigation(pattern4);
    });
  }
}
