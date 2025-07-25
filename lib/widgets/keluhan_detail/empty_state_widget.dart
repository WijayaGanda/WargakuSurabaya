import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';

class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onRetry;
  final String? retryButtonText;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onRetry,
    this.retryButtonText,
  });

  // Factory constructors for common empty states
  factory EmptyStateWidget.noKeluhanFound() {
    return const EmptyStateWidget(
      icon: Icons.inbox_outlined,
      title: 'Belum ada keluhan',
      subtitle:
          'Anda belum memiliki riwayat pengaduan.\nSilakan buat pengaduan baru.',
    );
  }

  factory EmptyStateWidget.noChatFound() {
    return const EmptyStateWidget(
      icon: Icons.chat_bubble_outline,
      title: 'Belum ada tanggapan',
      subtitle:
          'Belum ada percakapan untuk keluhan ini.\nMulai percakapan dengan mengirim pesan.',
    );
  }

  factory EmptyStateWidget.error({
    required String message,
    VoidCallback? onRetry,
  }) {
    return EmptyStateWidget(
      icon: Icons.error_outline,
      title: 'Terjadi Kesalahan',
      subtitle: message,
      onRetry: onRetry,
      retryButtonText: 'Coba Lagi',
    );
  }

  factory EmptyStateWidget.tokenNotAvailable() {
    return const EmptyStateWidget(
      icon: Icons.lock_outline,
      title: 'Sesi Berakhir',
      subtitle:
          'Sesi login Anda telah berakhir.\nSilakan login kembali untuk melanjutkan.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: AppTheme.grey.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.grey.withValues(alpha: 0.8),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onRetry,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryRed,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  retryButtonText ?? 'Coba Lagi',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
