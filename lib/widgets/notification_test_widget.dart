import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_messaging/firebase_messaging.dart';
import '../providers/auth_provider.dart';
import '../providers/fcm_provider.dart';
import '../providers/notification_provider.dart';
import '../services/fcm_service.dart';
import '../utils/app_theme.dart';

class NotificationTestWidget extends StatelessWidget {
  const NotificationTestWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<AuthProvider, FCMProvider, NotificationProvider>(
      builder:
          (context, authProvider, fcmProvider, notificationProvider, child) {
        // Only show for logged in users
        if (!authProvider.isLoggedIn || authProvider.user == null) {
          return const SizedBox.shrink();
        }

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.notifications_active,
                      color: AppTheme.primaryRed,
                      size: 24,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'Notifikasi Push',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // FCM Status
                _buildStatusRow(
                  'FCM Service',
                  fcmProvider.isInitialized,
                ),

                // FCM Token
                if (fcmProvider.fcmToken != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Token: ${fcmProvider.fcmToken!.substring(0, 20)}...',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ),

                // Registration Status
                _buildStatusRow(
                  'FCM Terdaftar',
                  fcmProvider.isRegistered,
                ),

                // Registration Message
                if (fcmProvider.lastRegistrationMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      fcmProvider.lastRegistrationMessage!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                      ),
                    ),
                  ),

                // Registration Error
                if (fcmProvider.lastRegistrationError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      fcmProvider.lastRegistrationError!,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                // Action Buttons
                Row(
                  children: [
                    // Register FCM Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: fcmProvider.isRegistering
                            ? null
                            : () => _registerFCM(
                                context, authProvider, fcmProvider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryRed,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        child: fcmProvider.isRegistering
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : const Text(
                                'Daftar FCM',
                                style: TextStyle(fontSize: 12),
                              ),
                      ),
                    ),

                    const SizedBox(width: 8),

                    // Test Notification Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: notificationProvider.isSendingNotification
                            ? null
                            : () => _testNotification(
                                context, authProvider, notificationProvider),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryPink,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                        ),
                        child: notificationProvider.isSendingNotification
                            ? const SizedBox(
                                height: 16,
                                width: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              )
                            : const Text(
                                'Test Notif',
                                style: TextStyle(fontSize: 12),
                              ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Debug FCM Token
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _debugFCMToken(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Debug FCM Token'),
                  ),
                ),

                const SizedBox(height: 8),

                // Local Test Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _testLocalNotification(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.grey,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text(
                      'Test Notifikasi Lokal',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Monitor Firebase Messages Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _monitorFirebaseMessages(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text(
                      'Start Firebase Monitoring',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Validate Token Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _validateTokenWithFirebase(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text(
                      'Validate & Regenerate Token',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Test API Connection Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _testAPIConnection(context, authProvider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text(
                      'Test Koneksi API',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Test FCM Service Status Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _testFCMServiceStatus(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 8),
                    ),
                    child: const Text(
                      'Test FCM Service Status',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusRow(String label, bool isActive) {
    return Row(
      children: [
        Icon(
          isActive ? Icons.check_circle : Icons.cancel,
          color: isActive ? Colors.green : Colors.red,
          size: 16,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 14),
        ),
        const Spacer(),
        Text(
          isActive ? 'Aktif' : 'Tidak Aktif',
          style: TextStyle(
            fontSize: 12,
            color: isActive ? Colors.green : Colors.red,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Future<void> _registerFCM(
    BuildContext context,
    AuthProvider authProvider,
    FCMProvider fcmProvider,
  ) async {
    final user = authProvider.user;
    final accessToken = authProvider.token;

    if (user == null || accessToken == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data user atau token tidak tersedia'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final success = await fcmProvider.registerFCMTokenForUser(
      accessToken: accessToken,
      nik: user.nik,
      role: user.role,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'FCM token berhasil didaftarkan'
                : fcmProvider.lastRegistrationError ??
                    'Gagal mendaftarkan FCM token',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  Future<void> _testNotification(
    BuildContext context,
    AuthProvider authProvider,
    NotificationProvider notificationProvider,
  ) async {
    final user = authProvider.user;
    final accessToken = authProvider.token;

    if (user == null || accessToken == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Data user atau token tidak tersedia'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    final success = await notificationProvider.testNotification(
      accessToken: accessToken,
      userNik: user.nik,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? 'Test notifikasi berhasil dikirim'
                : notificationProvider.lastNotificationError ??
                    'Gagal mengirim test notifikasi',
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
    }
  }

  static Future<void> _debugFCMToken(BuildContext context) async {
    try {
      final token = await FCMService.getToken();
      developer.log('🔍 Current FCM Token: $token', name: 'FCM_DEBUG');

      if (!context.mounted) return;

      if (token != null && token.isNotEmpty) {
        // Show token info without deleting
        developer.log('🔍 Token length: ${token.length}', name: 'FCM_DEBUG');
        developer.log('🔍 Token prefix: ${token.substring(0, 20)}...',
            name: 'FCM_DEBUG');

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'FCM Token found! Length: ${token.length} chars. Check console for details.'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        developer.log('❌ FCM Token is null or empty', name: 'FCM_DEBUG');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ FCM token not found'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      developer.log('❌ Error debugging FCM token: $e', name: 'FCM_DEBUG');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  static Future<void> _testLocalNotification(BuildContext context) async {
    try {
      await FCMService.testLocalNotification();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test notifikasi lokal dikirim'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  static Future<void> _monitorFirebaseMessages(BuildContext context) async {
    try {
      developer.log('🔍 Starting Firebase message monitoring...',
          name: 'FCM_MONITOR');

      // Monitor foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        developer.log('📨 FOREGROUND MESSAGE RECEIVED!', name: 'FCM_MONITOR');
        developer.log('📨 Message ID: ${message.messageId}',
            name: 'FCM_MONITOR');
        developer.log('📨 From: ${message.from}', name: 'FCM_MONITOR');
        developer.log('📨 Title: ${message.notification?.title}',
            name: 'FCM_MONITOR');
        developer.log('📨 Body: ${message.notification?.body}',
            name: 'FCM_MONITOR');
        developer.log('📨 Data: ${message.data}', name: 'FCM_MONITOR');
        developer.log('📨 Sent Time: ${message.sentTime}', name: 'FCM_MONITOR');
        developer.log('📨 TTL: ${message.ttl}', name: 'FCM_MONITOR');

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '📨 FCM Message diterima: ${message.notification?.title ?? "No title"}'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
            ),
          );
        }
      });

      // Monitor background messages (when app is opened from background)
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        developer.log('📨 BACKGROUND MESSAGE OPENED!', name: 'FCM_MONITOR');
        developer.log('📨 Message ID: ${message.messageId}',
            name: 'FCM_MONITOR');
        developer.log('📨 Title: ${message.notification?.title}',
            name: 'FCM_MONITOR');
        developer.log('📨 Body: ${message.notification?.body}',
            name: 'FCM_MONITOR');
        developer.log('📨 Data: ${message.data}', name: 'FCM_MONITOR');
      });

      // Check for initial message (when app is opened from terminated state)
      final initialMessage =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initialMessage != null) {
        developer.log('📨 INITIAL MESSAGE FOUND!', name: 'FCM_MONITOR');
        developer.log('📨 Message ID: ${initialMessage.messageId}',
            name: 'FCM_MONITOR');
        developer.log('📨 Title: ${initialMessage.notification?.title}',
            name: 'FCM_MONITOR');
        developer.log('📨 Body: ${initialMessage.notification?.body}',
            name: 'FCM_MONITOR');
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                '🔍 Firebase message monitoring started. Check console for logs.'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      developer.log('❌ Error monitoring Firebase messages: $e',
          name: 'FCM_MONITOR');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  static Future<void> _validateTokenWithFirebase(BuildContext context) async {
    try {
      developer.log('🔍 Validating token with Firebase...',
          name: 'FCM_VALIDATE');

      final token = await FCMService.getToken();
      if (token == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('❌ No FCM token'), backgroundColor: Colors.red),
          );
        }
        return;
      }

      developer.log('🔍 Current token: ${token.substring(0, 30)}...',
          name: 'FCM_VALIDATE');

      // Test if we can refresh token
      await FirebaseMessaging.instance.deleteToken();
      developer.log('🔍 Old token deleted', name: 'FCM_VALIDATE');

      await Future.delayed(const Duration(seconds: 2));

      final newToken = await FirebaseMessaging.instance.getToken();
      developer.log('🔍 New token generated: ${newToken?.substring(0, 30)}...',
          name: 'FCM_VALIDATE');

      if (!context.mounted) return;

      if (newToken != null && newToken != token) {
        developer.log('✅ Token regenerated successfully', name: 'FCM_VALIDATE');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Token berhasil diregenerasi! Check console'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Gagal regenerasi token'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      developer.log('❌ Error validating token: $e', name: 'FCM_VALIDATE');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  static Future<void> _testFCMServiceStatus(BuildContext context) async {
    try {
      developer.log('🔍 Testing FCM service status...', name: 'FCM_STATUS');

      // Check Firebase Messaging initialization
      final authStatus =
          await FirebaseMessaging.instance.getNotificationSettings();
      developer.log(
          '🔍 FCM Authorization Status: ${authStatus.authorizationStatus}',
          name: 'FCM_STATUS');
      developer.log('🔍 FCM Alert Setting: ${authStatus.alert}',
          name: 'FCM_STATUS');
      developer.log('🔍 FCM Badge Setting: ${authStatus.badge}',
          name: 'FCM_STATUS');
      developer.log('🔍 FCM Sound Setting: ${authStatus.sound}',
          name: 'FCM_STATUS');

      // Check if we can get token
      final token = await FirebaseMessaging.instance.getToken();
      developer.log('🔍 FCM Token available: ${token != null ? "YES" : "NO"}',
          name: 'FCM_STATUS');
      if (token != null) {
        developer.log('🔍 Token length: ${token.length}', name: 'FCM_STATUS');
      }

      // Check if app is in foreground
      developer.log('🔍 App state: Foreground', name: 'FCM_STATUS');

      // Test if we can listen for messages
      developer.log('🔍 Setting up message listener...', name: 'FCM_STATUS');
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        developer.log('🔍 Test listener received message: ${message.messageId}',
            name: 'FCM_STATUS');
      });

      if (!context.mounted) return;

      String statusMessage = '''
FCM Status:
• Authorization: ${authStatus.authorizationStatus}
• Token: ${token != null ? "Available" : "Not available"}
• Alert: ${authStatus.alert}
• Badge: ${authStatus.badge}
• Sound: ${authStatus.sound}
Check console for full details.
''';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(statusMessage),
          backgroundColor: token != null ? Colors.green : Colors.orange,
          duration: const Duration(seconds: 5),
        ),
      );
    } catch (e) {
      developer.log('❌ Error testing FCM service status: $e',
          name: 'FCM_STATUS');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  static Future<void> _testAPIConnection(
      BuildContext context, AuthProvider authProvider) async {
    try {
      developer.log('🔍 Testing API connection...', name: 'API_TEST');

      // Start monitoring first
      await _monitorFirebaseMessages(context);

      // Get current FCM token
      final token = await FCMService.getToken();
      if (token == null || token.isEmpty) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ No FCM token available'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      developer.log('🔍 FCM Token available: ${token.substring(0, 20)}...',
          name: 'API_TEST');

      // Test sending notification to self
      const String baseUrl = 'https://wargaku.surabaya.go.id/api/v1';
      final String? accessToken = authProvider.token;

      if (accessToken == null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('❌ No access token available'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      developer.log('🔍 Sending test notification via API...',
          name: 'API_TEST');

      final requestBody = {
        'nik': authProvider.user?.nik ?? 'test_nik',
        'title': 'Test API Debug Firebase',
        'body':
            'Test notifikasi debug dari API untuk monitoring Firebase - ${DateTime.now().toString()}',
      };

      developer.log('🔍 Request body: $requestBody', name: 'API_TEST');

      final response = await http.post(
        Uri.parse('$baseUrl/send-notif'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $accessToken',
        },
        body: json.encode(requestBody),
      );

      developer.log('🔍 API Response status: ${response.statusCode}',
          name: 'API_TEST');
      developer.log('🔍 API Response headers: ${response.headers}',
          name: 'API_TEST');
      developer.log('🔍 API Response body: ${response.body}', name: 'API_TEST');

      if (!context.mounted) return;

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        developer.log('🔍 Parsed response: $responseData', name: 'API_TEST');

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ API berhasil! Menunggu Firebase message...'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Wait a bit to see if Firebase message arrives
        developer.log(
            '⏳ Menunggu 15 detik untuk melihat apakah notifikasi Firebase diterima...',
            name: 'API_TEST');
        developer.log(
            '⏳ Silakan perhatikan console log untuk melihat pesan Firebase yang masuk...',
            name: 'API_TEST');

        await Future.delayed(const Duration(seconds: 15));

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('⏳ Timeout monitoring. Check console logs untuk hasil.'),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 3),
            ),
          );
        }
      } else {
        final errorBody = response.body;
        developer.log('❌ API Error: ${response.statusCode} - $errorBody',
            name: 'API_TEST');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ API test gagal: ${response.statusCode}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      developer.log('❌ Error testing API connection: $e', name: 'API_TEST');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
