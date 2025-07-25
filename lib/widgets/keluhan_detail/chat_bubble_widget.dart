import 'package:flutter/material.dart';
import '../../models/tanggapan_model.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../utils/image_utils.dart';
import 'package:provider/provider.dart';

class ChatBubbleWidget extends StatelessWidget {
  final TanggapanModel tanggapan;
  final bool isFromOPD;

  const ChatBubbleWidget({
    super.key,
    required this.tanggapan,
    required this.isFromOPD,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: isFromOPD
            ? LinearGradient(
                colors: [
                  AppTheme.lightGrey.withValues(alpha: 0.3),
                  AppTheme.lightGrey.withValues(alpha: 0.1),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : LinearGradient(
                colors: [
                  AppTheme.primaryRed.withValues(alpha: 0.1),
                  AppTheme.primaryRed.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft:
              isFromOPD ? const Radius.circular(6) : const Radius.circular(20),
          bottomRight:
              isFromOPD ? const Radius.circular(20) : const Radius.circular(6),
        ),
        border: Border.all(
          color: isFromOPD
              ? AppTheme.lightGrey.withValues(alpha: 0.4)
              : AppTheme.primaryRed.withValues(alpha: 0.2),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: (isFromOPD ? Colors.black : AppTheme.primaryRed)
                .withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with sender name and institution
            Row(
              children: [
                // Avatar circle
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    gradient: isFromOPD
                        ? LinearGradient(
                            colors: [
                              AppTheme.grey.withValues(alpha: 0.8),
                              AppTheme.grey.withValues(alpha: 0.6),
                            ],
                          )
                        : AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFromOPD ? Icons.business_rounded : Icons.person_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tanggapan.user ?? 'Unknown User',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkGrey,
                            ),
                          ),
                          if (tanggapan.instansi != null &&
                              tanggapan.instansi!.isNotEmpty)
                            Text(
                              tanggapan.instansi!,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppTheme.grey.withValues(alpha: 0.8),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: isFromOPD
                        ? LinearGradient(
                            colors: [
                              AppTheme.grey.withValues(alpha: 0.2),
                              AppTheme.grey.withValues(alpha: 0.1),
                            ],
                          )
                        : AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isFromOPD ? 'OPD' : 'USER',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isFromOPD ? AppTheme.grey : Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Message content
            Text(
              tanggapan.tanggapan,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.darkGrey,
                height: 1.5,
                fontWeight: FontWeight.w500,
              ),
            ),

            // Show image if available
            if (tanggapan.hasFoto && tanggapan.fotoUrl != null) ...[
              const SizedBox(height: 12),
              ImageUtils.buildZoomableImage(
                imageUrl: tanggapan.fotoUrl!,
                onTap: () =>
                    ImageUtils.showImageFullscreen(context, tanggapan.fotoUrl!),
                height: 200,
              ),
            ],

            const SizedBox(height: 12),

            // Timestamp
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(
                  Icons.access_time_rounded,
                  size: 12,
                  color: AppTheme.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  tanggapan.formattedDate,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
