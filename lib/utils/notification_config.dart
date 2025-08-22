import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart';

class NotificationConfig {
  static const String channelId = 'wargaku_channel';
  static const String channelName = 'Wargaku Notifications';
  static const String channelDescription = 'Notifikasi dari aplikasi Wargaku';

  static const AndroidNotificationDetails androidDetails =
      AndroidNotificationDetails(
    channelId,
    channelName,
    channelDescription: channelDescription,
    importance: Importance.high,
    priority: Priority.high,
    showWhen: true,
    enableVibration: true,
    enableLights: true,
    playSound: true,
    icon: '@mipmap/logo',
    visibility: NotificationVisibility.public,
  );

  static const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
    badgeNumber: 1,
  );

  static const NotificationDetails platformChannelSpecifics =
      NotificationDetails(
    android: androidDetails,
    iOS: iosDetails,
  );

  /// Create notification channel for Android
  static Future<void> createNotificationChannel() async {
    try {
      final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
          FlutterLocalNotificationsPlugin();

      // Create Android notification channel
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        channelId,
        channelName,
        description: channelDescription,
        importance: Importance.high,
        enableVibration: true,
        enableLights: true,
        playSound: true,
      );

      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);

      debugPrint('✅ Notification channel created: $channelId');
    } catch (e) {
      debugPrint('❌ Error creating notification channel: $e');
    }
  }

  /// Show notification using the configured channel
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
          FlutterLocalNotificationsPlugin();

      await flutterLocalNotificationsPlugin.show(
        id,
        title,
        body,
        platformChannelSpecifics,
        payload: payload,
      );

      debugPrint('✅ Notification shown: $title');
    } catch (e) {
      debugPrint('❌ Error showing notification: $e');
    }
  }
}
