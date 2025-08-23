import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:device_info_plus/device_info_plus.dart';
import '../utils/notification_config.dart';
import 'notification_navigation_service.dart';

class FCMService {
  static const String _baseUrl = 'https://wargaku.surabaya.go.id/api/v1';

  static final FirebaseMessaging _firebaseMessaging =
      FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static String? _fcmToken;
  static bool _isInitialized = false;

  /// Initialize FCM service
  static Future<void> initialize() async {
    if (_isInitialized) {
      debugPrint('🔔 FCMService already initialized');
      return;
    }

    try {
      debugPrint('🔔 Initializing FCM Service...');

      // Request permission first
      final hasPermission = await _requestPermission();
      if (!hasPermission) {
        debugPrint('❌ FCM initialization failed: No notification permission');
        // Don't return here - still initialize for potential future permission grant
        debugPrint(
            '⚠️ Continuing initialization without permission for future use');
      }

      // Initialize local notifications
      await _initializeLocalNotifications();

      // Get FCM token (might fail if no permission)
      await _getFCMToken();

      // Setup foreground message handling
      _setupForegroundMessageHandling();

      // Setup background message handling
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);

      // Setup token refresh handling
      _setupTokenRefreshHandling();

      // Setup notification tap handling
      _setupNotificationTapHandling();

      _isInitialized = true;
      debugPrint('✅ FCM Service initialized successfully');
      debugPrint('🔑 FCM Token available: ${_fcmToken != null}');
      debugPrint('🔑 Has Permission: $hasPermission');
      if (_fcmToken != null) {
        debugPrint('🔑 FCM Token: ${_fcmToken!.substring(0, 50)}...');
      } else {
        debugPrint('⚠️ FCM Token not available - check permissions');
      }
    } catch (e) {
      debugPrint('❌ Error initializing FCM Service: $e');
      debugPrint('❌ Error type: ${e.runtimeType}');
      // Set as initialized even with errors to prevent repeated attempts
      _isInitialized = true;
    }
  }

  /// Request notification permission
  static Future<bool> _requestPermission() async {
    try {
      final settings = await _firebaseMessaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      debugPrint('🔔 Permission status: ${settings.authorizationStatus}');
      debugPrint('🔔 Alert setting: ${settings.alert}');
      debugPrint('🔔 Badge setting: ${settings.badge}');
      debugPrint('🔔 Sound setting: ${settings.sound}');

      final bool isAuthorized =
          settings.authorizationStatus == AuthorizationStatus.authorized;
      final bool isProvisional =
          settings.authorizationStatus == AuthorizationStatus.provisional;

      if (isAuthorized) {
        debugPrint('✅ Notification permission granted');
        return true;
      } else if (isProvisional) {
        debugPrint('⚠️ Provisional notification permission granted');
        return true;
      } else {
        debugPrint(
            '❌ Notification permission denied: ${settings.authorizationStatus}');
        return false;
      }
    } catch (e) {
      debugPrint('❌ Error requesting permission: $e');
      return false;
    }
  }

  /// Initialize local notifications
  static Future<void> _initializeLocalNotifications() async {
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/logo');
      const iosSettings = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Create notification channel for Android
      await NotificationConfig.createNotificationChannel();

      debugPrint('✅ Local notifications initialized');
    } catch (e) {
      debugPrint('❌ Error initializing local notifications: $e');
    }
  }

  /// Get FCM token
  static Future<String?> _getFCMToken() async {
    try {
      debugPrint('🔑 Getting FCM token...');

      // Check permission first
      final settings = await _firebaseMessaging.getNotificationSettings();
      debugPrint('🔑 Notification permission: ${settings.authorizationStatus}');

      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        debugPrint('❌ Notification permission denied, cannot get FCM token');
        return null;
      }

      _fcmToken = await _firebaseMessaging.getToken();

      if (_fcmToken != null && _fcmToken!.isNotEmpty) {
        debugPrint('✅ FCM Token obtained: ${_fcmToken!.substring(0, 20)}...');
        debugPrint('🔑 Token length: ${_fcmToken!.length}');
      } else {
        debugPrint('❌ Failed to get FCM token - token is null or empty');
      }

      return _fcmToken;
    } catch (e) {
      debugPrint('❌ Error getting FCM token: $e');
      debugPrint('❌ Error type: ${e.runtimeType}');
      return null;
    }
  }

  /// Get current FCM token
  static String? get fcmToken => _fcmToken;

  /// Refresh FCM token
  static Future<String?> refreshToken() async {
    try {
      await _firebaseMessaging.deleteToken();
      return await _getFCMToken();
    } catch (e) {
      debugPrint('❌ Error refreshing FCM token: $e');
      return null;
    }
  }

  /// Setup foreground message handling
  static void _setupForegroundMessageHandling() {
    debugPrint('🔧 Setting up FCM message handlers...');

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('📲 ===== FOREGROUND FCM MESSAGE RECEIVED =====');
      debugPrint('📲 Message ID: ${message.messageId}');
      debugPrint('📲 From: ${message.from}');
      debugPrint('📲 Category: ${message.category}');
      debugPrint('📲 CollapseKey: ${message.collapseKey}');
      debugPrint('📲 ContentAvailable: ${message.contentAvailable}');
      debugPrint('📲 MutableContent: ${message.mutableContent}');
      debugPrint('📲 TTL: ${message.ttl}');
      debugPrint('📲 SenderId: ${message.senderId}');
      debugPrint('📲 Data: ${message.data}');
      debugPrint('📲 Data keys: ${message.data.keys.toList()}');
      debugPrint('📲 Data values: ${message.data.values.toList()}');

      if (message.notification != null) {
        debugPrint('📲 ✅ Notification payload exists:');
        debugPrint('📲   Title: ${message.notification!.title}');
        debugPrint('📲   Body: ${message.notification!.body}');
        debugPrint('📲   Android: ${message.notification!.android?.toMap()}');
        debugPrint('📲   Apple: ${message.notification!.apple?.toMap()}');
        debugPrint('📲 Calling _showLocalNotification...');
        _showLocalNotification(message);
      } else {
        debugPrint('📲 ❌ No notification payload, checking data...');
        if (message.data.isNotEmpty) {
          debugPrint('📲 📦 Data-only message, creating custom notification');
          final title =
              message.data['title'] ?? message.data['judul'] ?? 'Wargaku';
          final body = message.data['body'] ??
              message.data['pesan'] ??
              message.data['message'] ??
              'Anda memiliki notifikasi baru';

          debugPrint('📲 Using title: $title');
          debugPrint('📲 Using body: $body');

          _showCustomNotification(
            id: message.hashCode,
            title: title,
            body: body,
            payload: jsonEncode(message.data),
          );
        } else {
          debugPrint('📲 ❌ Empty message - no notification and no data');
        }
      }
      debugPrint('📲 =========================================');
    }, onError: (error) {
      debugPrint('❌ Error in onMessage listener: $error');
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('📲 === APP OPENED FROM NOTIFICATION ===');
      debugPrint('📲 Message ID: ${message.messageId}');
      debugPrint('📲 Data: ${message.data}');
      debugPrint('📲 ======================================');

      // Add small delay to ensure navigation is ready
      Future.delayed(const Duration(milliseconds: 500), () {
        debugPrint('📲 Delayed handling of opened app message...');
        _handleNotificationTap(message);
      });
    });
  }

  /// Setup notification tap handling for when app is opened from notification
  static void _setupNotificationTapHandling() {
    // Handle notification tap when app is opened from notification
    FirebaseMessaging.instance
        .getInitialMessage()
        .then((RemoteMessage? message) {
      if (message != null) {
        debugPrint('📲 App opened from notification: ${message.messageId}');
        debugPrint('📲 Message data: ${message.data}');

        // Add delay to ensure navigation is ready
        Future.delayed(const Duration(milliseconds: 1500), () {
          debugPrint('📲 Delayed handling of initial message...');
          _handleNotificationTap(message);
        });
      }
    });
  }

  /// Setup token refresh handling
  static void _setupTokenRefreshHandling() {
    _firebaseMessaging.onTokenRefresh.listen((String token) {
      debugPrint('🔄 FCM Token refreshed: ${token.substring(0, 20)}...');
      _fcmToken = token;

      // Update token on server if user is logged in
      // This should be called when token changes
      _updateTokenOnServer(token);
    });
  }

  /// Background message handler
  static Future<void> _firebaseMessagingBackgroundHandler(
      RemoteMessage message) async {
    debugPrint('📲 Background message received: ${message.messageId}');
    debugPrint('📲 Message data: ${message.data}');
  }

  /// Show local notification for foreground messages
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      debugPrint('📲 Showing local notification for FCM message...');
      await NotificationConfig.showNotification(
        id: message.hashCode,
        title: message.notification?.title ?? 'Wargaku',
        body: message.notification?.body ?? 'Anda memiliki notifikasi baru',
        payload: jsonEncode(message.data),
      );
      debugPrint('✅ Local notification shown successfully');
    } catch (e) {
      debugPrint('❌ Error showing local notification: $e');
    }
  }

  /// Show custom notification with specific content
  static Future<void> _showCustomNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    try {
      debugPrint('📲 Showing custom notification...');
      debugPrint('📲 Title: $title');
      debugPrint('📲 Body: $body');

      await NotificationConfig.showNotification(
        id: id,
        title: title,
        body: body,
        payload: payload,
      );
      debugPrint('✅ Custom notification shown successfully');
    } catch (e) {
      debugPrint('❌ Error showing custom notification: $e');
    }
  }

  /// Handle notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    try {
      if (response.payload != null) {
        final data = jsonDecode(response.payload!);
        debugPrint('📲 Notification tapped with data: $data');
        NotificationNavigationService.handleNotificationNavigation(data);
      } else {
        debugPrint('📲 Notification tapped without payload - opening main app');
        NotificationNavigationService.handleNotificationNavigation({});
      }
    } catch (e) {
      debugPrint('❌ Error handling notification tap: $e');
      // Fallback: buka aplikasi utama
      NotificationNavigationService.handleNotificationNavigation({});
    }
  }

  /// Handle notification tap from FCM
  static void _handleNotificationTap(RemoteMessage message) {
    debugPrint('📲 FCM notification tapped: ${message.data}');
    NotificationNavigationService.handleNotificationNavigation(message.data);
  }

  /// Get device name for FCM registration
  static Future<String> _getDeviceName() async {
    try {
      final deviceInfo = DeviceInfoPlugin();

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        return '${androidInfo.brand} ${androidInfo.model}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        return '${iosInfo.name} (${iosInfo.model})';
      }

      return 'Unknown Device';
    } catch (e) {
      debugPrint('❌ Error getting device name: $e');
      return 'Unknown Device';
    }
  }

  /// Register FCM token with server
  static Future<Map<String, dynamic>> registerFCMToken({
    required String accessToken,
    required String nik,
  }) async {
    try {
      debugPrint('📝 FCMService: Starting FCM token registration...');
      debugPrint('📝 - NIK: $nik');
      debugPrint('📝 - Access Token: ${accessToken.substring(0, 10)}...');
      debugPrint('📝 - FCM Initialized: $_isInitialized');

      if (!_isInitialized) {
        debugPrint('❌ FCMService not initialized');
        return {
          'success': false,
          'message': 'FCM service belum diinisialisasi',
        };
      }

      // Ensure we have FCM token
      final token = _fcmToken ?? await _getFCMToken();
      if (token == null || token.isEmpty) {
        debugPrint('❌ FCM token tidak tersedia atau kosong');
        debugPrint('❌ Current _fcmToken: $_fcmToken');
        debugPrint('❌ Attempting to get new token...');

        // Try to get token again
        final newToken = await _getFCMToken();
        if (newToken == null || newToken.isEmpty) {
          return {
            'success': false,
            'message':
                'FCM token tidak tersedia. Pastikan notifikasi diizinkan.',
          };
        }
      }

      // Get device name
      final deviceName = await _getDeviceName();

      debugPrint('📝 Registration parameters:');
      debugPrint('📝 - FCM Token: ${token!.substring(0, 20)}...');
      debugPrint('📝 - Device Name: $deviceName');
      debugPrint('📝 - Token length: ${token.length}');

      const String url = '$_baseUrl/insert-fcm';

      // Create multipart request
      var request = http.MultipartRequest('POST', Uri.parse(url));

      // Add authorization header
      request.headers.addAll({
        'Authorization': 'Bearer $accessToken',
        'Accept': 'application/json',
      });

      // Add form fields
      request.fields.addAll({
        'nik': nik,
        'fcm_token': token,
        'device_name': deviceName,
      });

      debugPrint('📤 Sending FCM registration request...');
      debugPrint('📤 URL: $url');
      debugPrint('📤 Headers: ${request.headers}');
      debugPrint('📤 Fields: ${request.fields}');

      // Send request with timeout
      final streamResponse = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          debugPrint('⏰ FCM registration request timeout');
          throw Exception('Request timeout');
        },
      );

      final response = await http.Response.fromStream(streamResponse);

      debugPrint('📥 FCM registration response:');
      debugPrint('📥 - Status Code: ${response.statusCode}');
      debugPrint('📥 - Headers: ${response.headers}');
      debugPrint('📥 - Body: ${response.body}');

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        if (data is Map<String, dynamic>) {
          final bool success = data['status'] == true;

          debugPrint('✅ FCM registration response parsed:');
          debugPrint('   - status: ${data['status']}');
          debugPrint('   - message: ${data['message']}');
          debugPrint('   - success: $success');
          debugPrint('   - full data: $data');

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
          debugPrint('❌ Parsed error data: $errorData');
        } catch (e) {
          debugPrint('❌ Could not parse error response: $e');
        }

        return {
          'success': false,
          'message': errorMessage,
          'statusCode': response.statusCode,
          'responseBody': response.body,
        };
      }
    } catch (e) {
      debugPrint('❌ FCM registration exception: $e');
      debugPrint('❌ Exception type: ${e.runtimeType}');
      return {
        'success': false,
        'message': 'Terjadi kesalahan: $e',
      };
    }
  }

  /// Update token on server when token refreshes
  static Future<void> _updateTokenOnServer(String newToken) async {
    try {
      // Note: Token update logic should be implemented here
      // This should check if user is logged in and update the token
      debugPrint(
          '🔄 Need to update FCM token on server: ${newToken.substring(0, 20)}...');
    } catch (e) {
      debugPrint('❌ Error updating token on server: $e');
    }
  }

  /// Check if FCM is available and initialized
  static bool get isInitialized => _isInitialized;

  /// Get current FCM token
  static Future<String?> getToken() async {
    try {
      return await _getFCMToken();
    } catch (e) {
      debugPrint('❌ Error getting FCM token: $e');
      return null;
    }
  }

  /// Delete current FCM token (for testing purposes)
  static Future<void> deleteToken() async {
    try {
      await FirebaseMessaging.instance.deleteToken();
      debugPrint('🗑️ FCM token deleted');
    } catch (e) {
      debugPrint('❌ Error deleting FCM token: $e');
    }
  }

  /// Test local notification (for debugging)
  static Future<void> testLocalNotification() async {
    try {
      debugPrint('🧪 Testing local notification...');
      await _showCustomNotification(
        id: 12345,
        title: 'Test Notifikasi Lokal',
        body:
            'Ini adalah test notifikasi lokal untuk memastikan sistem notifikasi berfungsi',
        payload: jsonEncode({'type': 'test', 'source': 'local'}),
      );
    } catch (e) {
      debugPrint('❌ Error testing local notification: $e');
    }
  }

  /// Clean up FCM service
  static Future<void> dispose() async {
    try {
      await _firebaseMessaging.deleteToken();
      _fcmToken = null;
      _isInitialized = false;
      debugPrint('🗑️ FCM Service disposed');
    } catch (e) {
      debugPrint('❌ Error disposing FCM Service: $e');
    }
  }
}
