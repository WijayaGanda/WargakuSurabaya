import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/captcha_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/captcha_widget.dart';

class CaptchaModal extends StatelessWidget {
  final VoidCallback onCaptchaCompleted;
  final VoidCallback onCaptchaFailed;

  const CaptchaModal({
    super.key,
    required this.onCaptchaCompleted,
    required this.onCaptchaFailed,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CaptchaProvider(),
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: AppTheme.lightGradient,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Verifikasi Keamanan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGrey,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(
                      Icons.close,
                      color: AppTheme.grey,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Description
              const Text(
                'Silakan geser slider untuk memverifikasi bahwa Anda bukan robot',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: AppTheme.darkGrey,
                  height: 1.5,
                ),
              ),

              const SizedBox(height: 24),

              // Captcha Widget
              CaptchaWidget(
                onCaptchaCompleted: onCaptchaCompleted,
                onCaptchaFailed: onCaptchaFailed,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
