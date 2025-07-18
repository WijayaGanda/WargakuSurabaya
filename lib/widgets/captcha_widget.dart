import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:slider_captcha/slider_captcha.dart';
import '../providers/captcha_provider.dart';
import '../utils/app_theme.dart';

class CaptchaWidget extends StatelessWidget {
  final VoidCallback onCaptchaCompleted;
  final VoidCallback onCaptchaFailed;

  const CaptchaWidget({
    super.key,
    required this.onCaptchaCompleted,
    required this.onCaptchaFailed,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<CaptchaProvider>(
      builder: (context, captchaProvider, child) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Captcha Slider
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppTheme.white,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.grey.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SliderCaptcha(
                controller: captchaProvider.sliderController,
                colorBar: AppTheme.primaryRed,
                colorCaptChar: AppTheme.white,
                image: _buildCaptchaImage(),
                onConfirm: (value) async {
                  final success = await captchaProvider.verifyCaptcha(value);

                  if (success) {
                    onCaptchaCompleted();
                  } else if (captchaProvider.isMaxAttemptsReached) {
                    // Auto close after showing max attempts message
                    Future.delayed(const Duration(seconds: 3), () {
                      onCaptchaFailed();
                    });
                  }
                },
                captchaSize: 30,
              ),
            ),

            const SizedBox(height: 20),

            // Error message
            if (captchaProvider.errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        captchaProvider.errorMessage!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            // Loading indicator
            else if (captchaProvider.isLoading)
              const Column(
                children: [
                  CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Memverifikasi...',
                    style: TextStyle(
                      color: AppTheme.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              )
            else
              const Text(
                'Geser slider dari kiri ke kanan untuk melanjutkan',
                style: TextStyle(
                  color: AppTheme.grey,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),

            const SizedBox(height: 16),

            // Reset button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: captchaProvider.isLoading
                      ? null
                      : () {
                          captchaProvider.resetCaptcha();
                        },
                  icon: Icon(
                    Icons.refresh,
                    color: captchaProvider.isLoading
                        ? AppTheme.grey
                        : AppTheme.primaryRed,
                    size: 18,
                  ),
                  label: Text(
                    'Reset Captcha',
                    style: TextStyle(
                      color: captchaProvider.isLoading
                          ? AppTheme.grey
                          : AppTheme.primaryRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                // Help button
                TextButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Geser slider dari kiri ke kanan untuk verifikasi'),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.help_outline,
                    color: AppTheme.grey,
                    size: 18,
                  ),
                  label: const Text(
                    'Bantuan',
                    style: TextStyle(
                      color: AppTheme.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildCaptchaImage() {
    return Container(
      width: 280,
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryRed.withValues(alpha: 0.1),
            AppTheme.primaryPink.withValues(alpha: 0.1),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned.fill(
            child: CustomPaint(
              painter: _CaptchaPatternPainter(),
            ),
          ),

          // Center content
          const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.security,
                  size: 40,
                  color: AppTheme.primaryRed,
                ),
                SizedBox(height: 8),
                Text(
                  'WARGAKU',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryRed,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'Verifikasi Keamanan',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptchaPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryRed.withValues(alpha: 0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Draw grid pattern
    for (double i = 0; i < size.width; i += 20) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        paint,
      );
    }

    for (double i = 0; i < size.height; i += 20) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
