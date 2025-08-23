import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/fcm_provider.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  @override
  void initState() {
    super.initState();
    // Refresh FCM status when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkFCMStatus();
    });
  }

  void _checkFCMStatus() {
    final fcmProvider = Provider.of<FCMProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Initialize FCM if not already initialized
    if (!fcmProvider.isInitialized) {
      fcmProvider.initializeFCM();
    }

    // Check registration status for current user
    if (authProvider.isLoggedIn &&
        authProvider.user != null &&
        fcmProvider.isInitialized &&
        !fcmProvider.isRegistered) {
      // Auto-check if FCM token is registered for this user
      _refreshRegistrationStatus();
    }
  }

  Future<void> _refreshRegistrationStatus() async {
    final fcmProvider = Provider.of<FCMProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.token != null && authProvider.user != null) {
      await fcmProvider.registerFCMTokenForUser(
        accessToken: authProvider.token!,
        nik: authProvider.user!.nik,
        role: authProvider.user!.role,
      );
    }
  }

  Future<void> _registerNotification() async {
    final fcmProvider = Provider.of<FCMProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.token == null || authProvider.user == null) {
      _showMessage('Data pengguna tidak tersedia', isError: true);
      return;
    }

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Mendaftarkan notifikasi...'),
          ],
        ),
      ),
    );

    try {
      final success = await fcmProvider.registerFCMTokenForUser(
        accessToken: authProvider.token!,
        nik: authProvider.user!.nik,
        role: authProvider.user!.role,
      );

      // Close loading dialog
      if (mounted) Navigator.of(context).pop();

      if (success) {
        _showMessage(
            'Notifikasi berhasil didaftarkan! Aplikasi sekarang dapat menerima notifikasi.');
      } else {
        _showMessage(
          fcmProvider.lastRegistrationError ?? 'Gagal mendaftarkan notifikasi',
          isError: true,
        );
      }
    } catch (e) {
      // Close loading dialog
      if (mounted) Navigator.of(context).pop();
      _showMessage('Terjadi kesalahan: $e', isError: true);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      appBar: AppBar(
        title: const Text(
          'Pengaturan Notifikasi',
          style: TextStyle(
            color: AppTheme.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: AppTheme.primaryRed,
        foregroundColor: AppTheme.white,
        elevation: 0,
      ),
      body: Consumer2<AuthProvider, FCMProvider>(
        builder: (context, authProvider, fcmProvider, child) {
          if (!authProvider.isLoggedIn || authProvider.user == null) {
            return const Center(
              child: Text(
                  'Anda harus login untuk mengakses pengaturan notifikasi'),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              await _refreshRegistrationStatus();
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header Info
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.primaryRed.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.notifications_active,
                                color: AppTheme.primaryRed,
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Notifikasi Push',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppTheme.darkGrey,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Kelola pengaturan notifikasi aplikasi',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppTheme.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Notification Status Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Status Notifikasi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                        const SizedBox(height: 16),

                        // FCM Service Status
                        _buildStatusItem(
                          icon: Icons.cloud_outlined,
                          label: 'Layanan Notifikasi',
                          status: fcmProvider.isInitialized,
                          statusText: fcmProvider.isInitialized
                              ? 'Aktif'
                              : 'Tidak Aktif',
                        ),

                        const SizedBox(height: 12),

                        // Registration Status
                        _buildStatusItem(
                          icon: Icons.app_registration,
                          label: 'Pendaftaran Notifikasi',
                          status: fcmProvider.isRegistered,
                          statusText: fcmProvider.isRegistered
                              ? 'Terdaftar'
                              : 'Belum Terdaftar',
                        ),

                        const SizedBox(height: 12),

                        // Overall Status
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: (fcmProvider.isInitialized &&
                                    fcmProvider.isRegistered)
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: (fcmProvider.isInitialized &&
                                      fcmProvider.isRegistered)
                                  ? Colors.green
                                  : Colors.orange,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                (fcmProvider.isInitialized &&
                                        fcmProvider.isRegistered)
                                    ? Icons.check_circle
                                    : Icons.info,
                                color: (fcmProvider.isInitialized &&
                                        fcmProvider.isRegistered)
                                    ? Colors.green
                                    : Colors.orange,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  (fcmProvider.isInitialized &&
                                          fcmProvider.isRegistered)
                                      ? 'Aplikasi dapat menerima notifikasi dengan baik'
                                      : 'Aplikasi belum dapat menerima notifikasi',
                                  style: TextStyle(
                                    color: (fcmProvider.isInitialized &&
                                            fcmProvider.isRegistered)
                                        ? Colors.green[700]
                                        : Colors.orange[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Show success message
                        if (fcmProvider.lastRegistrationMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.green,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle,
                                    color: Colors.green,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      fcmProvider.lastRegistrationMessage!,
                                      style: TextStyle(
                                        color: Colors.green[700],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        // Show error message
                        if (fcmProvider.lastRegistrationError != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.red,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.error,
                                    color: Colors.red,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      fcmProvider.lastRegistrationError!,
                                      style: TextStyle(
                                        color: Colors.red[700],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Action Button
                  if (!fcmProvider.isRegistered ||
                      fcmProvider.lastRegistrationError != null)
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: fcmProvider.isRegistering
                            ? null
                            : _registerNotification,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryRed,
                          foregroundColor: AppTheme.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: fcmProvider.isRegistering
                            ? const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                          AppTheme.white),
                                    ),
                                  ),
                                  SizedBox(width: 12),
                                  Text('Mendaftarkan...'),
                                ],
                              )
                            : const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.notification_add),
                                  SizedBox(width: 8),
                                  Text(
                                    'Aktifkan Notifikasi',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),

                  // Info Section
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: AppTheme.primaryRed,
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Informasi',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkGrey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildInfoItem(
                          'Notifikasi diaktifkan secara otomatis saat login',
                        ),
                        _buildInfoItem(
                          'Anda akan menerima notifikasi tentang update pengaduan',
                        ),
                        _buildInfoItem(
                          'Pengaturan notifikasi dapat diubah kapan saja',
                        ),
                        _buildInfoItem(
                          'Data notifikasi tidak mengandung informasi sensitif',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatusItem({
    required IconData icon,
    required String label,
    required bool status,
    required String statusText,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppTheme.grey,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.darkGrey,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: status
                ? Colors.green.withValues(alpha: 0.1)
                : Colors.red.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: status ? Colors.green : Colors.red,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                status ? Icons.check_circle : Icons.cancel,
                color: status ? Colors.green : Colors.red,
                size: 12,
              ),
              const SizedBox(width: 4),
              Text(
                statusText,
                style: TextStyle(
                  fontSize: 12,
                  color: status ? Colors.green[700] : Colors.red[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.fiber_manual_record,
            color: AppTheme.grey,
            size: 8,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.grey,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
