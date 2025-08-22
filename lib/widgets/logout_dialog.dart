import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/fcm_provider.dart';

/// Helper function to show logout dialog
Future<void> showLogoutDialog(
    BuildContext context, AuthProvider authProvider) async {
  bool clearSavedAccounts = false;

  final result = await showDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (BuildContext context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.logout,
                    color: Colors.red,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Konfirmasi Logout',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Apakah Anda yakin ingin keluar dari aplikasi?',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppTheme.grey,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.lightGrey.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.lightGrey.withValues(alpha: 0.5),
                    ),
                  ),
                  child: CheckboxListTile(
                    value: clearSavedAccounts,
                    onChanged: (bool? value) {
                      setState(() {
                        clearSavedAccounts = value ?? false;
                      });
                    },
                    title: const Text(
                      'Hapus semua akun tersimpan',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                    subtitle: Text(
                      'Menghapus daftar "Ingat Saya" untuk semua akun',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.grey.withValues(alpha: 0.8),
                      ),
                    ),
                    activeColor: Colors.red,
                    checkColor: Colors.white,
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text(
                  'Batal',
                  style: TextStyle(
                    color: AppTheme.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );

  if (result == true && context.mounted) {
    // Reset FCM Provider before logout
    final fcmProvider = context.read<FCMProvider>();
    fcmProvider.reset();

    await authProvider.logout(
      clearRememberedAccounts: clearSavedAccounts,
    );

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Logout berhasil!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
