import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/keluhan_provider.dart';
import '../../utils/app_theme.dart';

class RoleFilterWidget extends StatelessWidget {
  const RoleFilterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<KeluhanProvider>(
      builder: (context, keluhanProvider, child) {
        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Berdasarkan Pengadu',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.darkGrey,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: _buildFilterButton(
                      context: context,
                      title: 'Semua',
                      count: keluhanProvider.totalKeluhanCount,
                      isSelected: keluhanProvider.selectedRole.isEmpty,
                      onTap: () {
                        keluhanProvider.applyFilter(
                          keyword: keluhanProvider.keyword,
                          nomorTiket: keluhanProvider.nomorTiket,
                          kecamatan: keluhanProvider.selectedKecamatan,
                          kelurahan: keluhanProvider.selectedKelurahan,
                          status: keluhanProvider.selectedStatus,
                          kategori: keluhanProvider.selectedKategori,
                          topik: keluhanProvider.selectedTopik,
                          role: '', // Clear role filter
                          startDate: keluhanProvider.startDate,
                          endDate: keluhanProvider.endDate,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFilterButton(
                      context: context,
                      title: 'Warga',
                      count: keluhanProvider.wargaKeluhanCount,
                      isSelected: keluhanProvider.selectedRole == 'warga',
                      onTap: () {
                        keluhanProvider.applyFilter(
                          keyword: keluhanProvider.keyword,
                          nomorTiket: keluhanProvider.nomorTiket,
                          kecamatan: keluhanProvider.selectedKecamatan,
                          kelurahan: keluhanProvider.selectedKelurahan,
                          status: keluhanProvider.selectedStatus,
                          kategori: keluhanProvider.selectedKategori,
                          topik: keluhanProvider.selectedTopik,
                          role: 'warga', // Set role filter to warga
                          startDate: keluhanProvider.startDate,
                          endDate: keluhanProvider.endDate,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _buildFilterButton(
                      context: context,
                      title: 'OPD',
                      count: keluhanProvider.opdKeluhanCount,
                      isSelected: keluhanProvider.selectedRole == 'opd',
                      onTap: () {
                        keluhanProvider.applyFilter(
                          keyword: keluhanProvider.keyword,
                          nomorTiket: keluhanProvider.nomorTiket,
                          kecamatan: keluhanProvider.selectedKecamatan,
                          kelurahan: keluhanProvider.selectedKelurahan,
                          status: keluhanProvider.selectedStatus,
                          kategori: keluhanProvider.selectedKategori,
                          topik: keluhanProvider.selectedTopik,
                          role: 'opd', // Set role filter to opd
                          startDate: keluhanProvider.startDate,
                          endDate: keluhanProvider.endDate,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterButton({
    required BuildContext context,
    required String title,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryRed
                : AppTheme.lightGrey.withValues(alpha: 0.5),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppTheme.primaryRed.withValues(alpha: 0.2)
                  : Colors.black.withValues(alpha: 0.05),
              blurRadius: isSelected ? 8 : 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.2)
                    : AppTheme.primaryRed.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : AppTheme.primaryRed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
