import 'package:flutter/foundation.dart';
import '../services/notification_service.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationService _notificationService = NotificationService();

  bool _isSendingNotification = false;
  String? _lastNotificationError;
  String? _lastNotificationMessage;

  // Getters
  bool get isSendingNotification => _isSendingNotification;
  String? get lastNotificationError => _lastNotificationError;
  String? get lastNotificationMessage => _lastNotificationMessage;

  /// Send notification when OPD replies to a complaint
  ///
  /// This method should be called after OPD successfully sends a reply
  /// to notify the original complainant about the new response
  Future<bool> notifyUserAboutOpdReply({
    required String accessToken,
    required String userNik,
    required int keluhanId,
    String? nomorTiket,
    String? pesanBalasan,
    String? opdName,
  }) async {
    if (accessToken.isEmpty || userNik.isEmpty) {
      debugPrint(
          '❌ Cannot send notification: Missing access token or user NIK');
      return false;
    }

    _isSendingNotification = true;
    _lastNotificationError = null;
    _lastNotificationMessage = null;
    notifyListeners();

    try {
      debugPrint('🔔 NotificationProvider: Sending OPD reply notification');
      debugPrint('   - User NIK: $userNik');
      debugPrint('   - Keluhan ID: $keluhanId');
      debugPrint('   - Nomor Tiket: $nomorTiket');
      debugPrint('   - Pesan Balasan: $pesanBalasan');
      debugPrint('   - OPD Name: $opdName');

      final result = await _notificationService.sendOpdReplyNotification(
        accessToken: accessToken,
        userNik: userNik,
        keluhanId: keluhanId,
        nomorTiket: nomorTiket,
        pesanBalasan: pesanBalasan,
        opdName: opdName,
      );

      if (result['success'] == true) {
        _lastNotificationMessage =
            result['message'] ?? 'Notifikasi berhasil dikirim';
        debugPrint(
            '✅ Notification sent successfully: $_lastNotificationMessage');
        return true;
      } else {
        _lastNotificationError =
            result['message'] ?? 'Gagal mengirim notifikasi';
        debugPrint('❌ Failed to send notification: $_lastNotificationError');
        return false;
      }
    } catch (e) {
      _lastNotificationError = 'Terjadi kesalahan saat mengirim notifikasi: $e';
      debugPrint('❌ NotificationProvider error: $_lastNotificationError');
      return false;
    } finally {
      _isSendingNotification = false;
      notifyListeners();
    }
  }

  /// Send notification when complaint status changes
  Future<bool> notifyUserAboutStatusChange({
    required String accessToken,
    required String userNik,
    required int keluhanId,
    String? nomorTiket,
    required String newStatus,
  }) async {
    if (accessToken.isEmpty || userNik.isEmpty) {
      debugPrint(
          '❌ Cannot send status notification: Missing access token or user NIK');
      return false;
    }

    _isSendingNotification = true;
    _lastNotificationError = null;
    _lastNotificationMessage = null;
    notifyListeners();

    try {
      debugPrint('🔔 NotificationProvider: Sending status change notification');
      debugPrint('   - User NIK: $userNik');
      debugPrint('   - Keluhan ID: $keluhanId');
      debugPrint('   - Nomor Tiket: $nomorTiket');
      debugPrint('   - New Status: $newStatus');

      final result = await _notificationService.sendStatusChangeNotification(
        accessToken: accessToken,
        userNik: userNik,
        keluhanId: keluhanId,
        nomorTiket: nomorTiket,
        newStatus: newStatus,
      );

      if (result['success'] == true) {
        _lastNotificationMessage =
            result['message'] ?? 'Notifikasi berhasil dikirim';
        debugPrint(
            '✅ Status notification sent successfully: $_lastNotificationMessage');
        return true;
      } else {
        _lastNotificationError =
            result['message'] ?? 'Gagal mengirim notifikasi';
        debugPrint(
            '❌ Failed to send status notification: $_lastNotificationError');
        return false;
      }
    } catch (e) {
      _lastNotificationError = 'Terjadi kesalahan saat mengirim notifikasi: $e';
      debugPrint(
          '❌ NotificationProvider status change error: $_lastNotificationError');
      return false;
    } finally {
      _isSendingNotification = false;
      notifyListeners();
    }
  }

  /// Send custom notification
  Future<bool> sendCustomNotification({
    required String accessToken,
    required String userNik,
    required String title,
    required String body,
  }) async {
    if (accessToken.isEmpty || userNik.isEmpty) {
      debugPrint(
          '❌ Cannot send custom notification: Missing access token or user NIK');
      return false;
    }

    _isSendingNotification = true;
    _lastNotificationError = null;
    _lastNotificationMessage = null;
    notifyListeners();

    try {
      debugPrint('🔔 NotificationProvider: Sending custom notification');
      debugPrint('   - User NIK: $userNik');
      debugPrint('   - Title: $title');
      debugPrint('   - Body: $body');

      final result = await _notificationService.sendNotification(
        accessToken: accessToken,
        nik: userNik,
        title: title,
        body: body,
      );

      if (result['success'] == true) {
        _lastNotificationMessage =
            result['message'] ?? 'Notifikasi berhasil dikirim';
        debugPrint(
            '✅ Custom notification sent successfully: $_lastNotificationMessage');
        return true;
      } else {
        _lastNotificationError =
            result['message'] ?? 'Gagal mengirim notifikasi';
        debugPrint(
            '❌ Failed to send custom notification: $_lastNotificationError');
        return false;
      }
    } catch (e) {
      _lastNotificationError = 'Terjadi kesalahan saat mengirim notifikasi: $e';
      debugPrint(
          '❌ NotificationProvider custom notification error: $_lastNotificationError');
      return false;
    } finally {
      _isSendingNotification = false;
      notifyListeners();
    }
  }

  /// Test notification functionality
  Future<bool> testNotification({
    required String accessToken,
    required String userNik,
  }) async {
    if (accessToken.isEmpty || userNik.isEmpty) {
      debugPrint(
          '❌ Cannot send test notification: Missing access token or user NIK');
      return false;
    }

    _isSendingNotification = true;
    _lastNotificationError = null;
    _lastNotificationMessage = null;
    notifyListeners();

    try {
      debugPrint('🧪 NotificationProvider: Sending test notification');
      debugPrint('   - User NIK: $userNik');

      final result = await _notificationService.testNotification(
        accessToken: accessToken,
        testNik: userNik,
      );

      if (result['success'] == true) {
        _lastNotificationMessage =
            result['message'] ?? 'Test notifikasi berhasil dikirim';
        _lastNotificationError = null;

        debugPrint(
            '✅ NotificationProvider: Test notification sent successfully');
        debugPrint('   Message: $_lastNotificationMessage');

        notifyListeners();
        return true;
      } else {
        _lastNotificationError =
            result['message'] ?? 'Gagal mengirim test notifikasi';
        _lastNotificationMessage = null;

        debugPrint('❌ NotificationProvider: Failed to send test notification');
        debugPrint('   Error: $_lastNotificationError');

        notifyListeners();
        return false;
      }
    } catch (e) {
      _lastNotificationError =
          'Terjadi kesalahan saat mengirim test notifikasi: $e';
      _lastNotificationMessage = null;

      debugPrint('❌ NotificationProvider error: $_lastNotificationError');

      notifyListeners();
      return false;
    } finally {
      _isSendingNotification = false;
      notifyListeners();
    }
  }

  /// Clear notification messages
  void clearNotificationMessages() {
    _lastNotificationError = null;
    _lastNotificationMessage = null;
    notifyListeners();
  }
}
