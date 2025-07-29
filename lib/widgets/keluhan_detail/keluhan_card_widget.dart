import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/keluhan_model.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';

class KeluhanCardWidget extends StatelessWidget {
  final KeluhanModel keluhan;
  final VoidCallback onTap;

  const KeluhanCardWidget({
    super.key,
    required this.keluhan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12), // Kurangi margin bottom
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(16), // Kurangi border radius
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06), // Kurangi shadow
                blurRadius: 10, // Kurangi blur
                offset: const Offset(0, 2), // Kurangi offset
              ),
            ],
            border: Border.all(
              color: AppTheme.lightGrey
                  .withValues(alpha: 0.3), // Kurangi opacity border
              width: 0.5, // Kurangi width border
            ),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding:
                  const EdgeInsets.all(16), // Kurangi padding dari 20 to 16
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header dengan nomor dan status
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.primaryRed.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                keluhan.name,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryRed,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time,
                                  size: 14,
                                  color: AppTheme.grey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  keluhan.tanggalKeluhan,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.grey,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Row(
                        children: [
                          // Status badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: keluhan.statusColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(25),
                              border: Border.all(
                                color: keluhan.statusColor,
                                width: 1.5,
                              ),
                            ),
                            child: Text(
                              keluhan.statusText,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: keluhan.statusColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12), // Kurangi spacing dari 16 to 12

                  // Konten keluhan
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(
                        12), // Kurangi padding dari 16 to 12
                    decoration: BoxDecoration(
                      color: AppTheme.lightGrey
                          .withValues(alpha: 0.2), // Kurangi opacity
                      borderRadius:
                          BorderRadius.circular(10), // Kurangi border radius
                    ),
                    child: Text(
                      keluhan.keluhan,
                      style: const TextStyle(
                        fontSize: 13, // Kurangi font size
                        color: AppTheme.darkGrey,
                        height: 1.4, // Kurangi line height
                      ),
                      maxLines: 2, // Kurangi max lines dari 3 to 2
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  const SizedBox(height: 12), // Kurangi spacing dari 16 to 12

                  // Detail lokasi dan instansi
                  Container(
                    padding: const EdgeInsets.all(
                        10), // Kurangi padding dari 12 to 10
                    decoration: BoxDecoration(
                      color: Colors.blue
                          .withValues(alpha: 0.03), // Kurangi opacity
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: Colors.blue
                            .withValues(alpha: 0.15), // Kurangi opacity
                        width: 0.5, // Kurangi width
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 16,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${keluhan.kelurahan}, ${keluhan.kecamatan}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.darkGrey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                            height: 6), // Kurangi spacing dari 8 to 6
                        Row(
                          children: [
                            const Icon(
                              Icons.business_outlined,
                              size: 16,
                              color: Colors.blue,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                keluhan.instansi,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.darkGrey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 8), // Kurangi spacing dari 12 to 8

                  // Kategori, topik, dan role badge
                  Row(
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, // Kurangi padding dari 10 to 8
                            vertical: 4, // Kurangi padding dari 6 to 4
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.grey.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(
                                12), // Kurangi border radius
                          ),
                          child: Text(
                            keluhan.kategori,
                            style: const TextStyle(
                              fontSize: 10, // Kurangi font size dari 11 to 10
                              fontWeight: FontWeight.w600,
                              color: AppTheme.grey,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6), // Kurangi spacing dari 8 to 6
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, // Kurangi padding dari 10 to 8
                            vertical: 4, // Kurangi padding dari 6 to 4
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryRed.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(
                                12), // Kurangi border radius
                          ),
                          child: Text(
                            keluhan.topik,
                            style: const TextStyle(
                              fontSize: 10, // Kurangi font size dari 11 to 10
                              fontWeight: FontWeight.w600,
                              color: AppTheme.primaryRed,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ),
                      // Role badge - hanya tampil untuk admin/OPD
                      if (authProvider.isAdmin()) ...[
                        const SizedBox(width: 6),
                        Flexible(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  keluhan.getRoleColor().withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: keluhan.getRoleColor(),
                                width: 0.5,
                              ),
                            ),
                            child: Text(
                              keluhan.getRoleDisplayText(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: keluhan.getRoleColor(),
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
