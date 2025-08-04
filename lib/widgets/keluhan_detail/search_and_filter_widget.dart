import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/keluhan_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/keluhan_filter_modal.dart';

class SearchAndFilterBarWidget extends StatefulWidget {
  const SearchAndFilterBarWidget({super.key});

  @override
  State<SearchAndFilterBarWidget> createState() =>
      _SearchAndFilterBarWidgetState();
}

class _SearchAndFilterBarWidgetState extends State<SearchAndFilterBarWidget> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<KeluhanProvider, AuthProvider>(
      builder: (context, keluhanProvider, authProvider, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: 'Cari pengaduan...',
                        hintStyle: const TextStyle(color: AppTheme.grey),
                        prefixIcon:
                            const Icon(Icons.search, color: AppTheme.grey),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear,
                                    color: AppTheme.grey),
                                onPressed: () {
                                  setState(() {
                                    _searchController.clear();
                                  });
                                  // Reset search filter
                                  keluhanProvider.applyFilter(
                                    keyword: '',
                                    nomorTiket: keluhanProvider.nomorTiket,
                                    kecamatan:
                                        keluhanProvider.selectedKecamatan,
                                    kelurahan:
                                        keluhanProvider.selectedKelurahan,
                                    status: keluhanProvider.selectedStatus,
                                    kategori: keluhanProvider.selectedKategori,
                                    topik: keluhanProvider.selectedTopik,
                                    role: authProvider.isAdmin()
                                        ? keluhanProvider.selectedRole
                                        : '',
                                    startDate: keluhanProvider.startDate,
                                    endDate: keluhanProvider.endDate,
                                  );
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: AppTheme.lightGrey.withValues(alpha: 0.3),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                      ),
                      onChanged: (value) {
                        setState(
                            () {}); // Update UI untuk menampilkan/menyembunyikan tombol clear
                        keluhanProvider.applyFilter(
                          keyword: value,
                          nomorTiket: keluhanProvider.nomorTiket,
                          kecamatan: keluhanProvider.selectedKecamatan,
                          kelurahan: keluhanProvider.selectedKelurahan,
                          status: keluhanProvider.selectedStatus,
                          kategori: keluhanProvider.selectedKategori,
                          topik: keluhanProvider.selectedTopik,
                          role: authProvider.isAdmin()
                              ? keluhanProvider.selectedRole
                              : '', // Preserve role filter hanya untuk admin
                          startDate: keluhanProvider.startDate,
                          endDate: keluhanProvider.endDate,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 48, // Sesuaikan dengan tinggi search field
                    decoration: BoxDecoration(
                      gradient: keluhanProvider.hasActiveFilters
                          ? AppTheme.primaryGradient
                          : null,
                      color: keluhanProvider.hasActiveFilters
                          ? null
                          : AppTheme.lightGrey.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Stack(
                      children: [
                        Center(
                          child: IconButton(
                            icon: Icon(
                              Icons.filter_list,
                              color: keluhanProvider.hasActiveFilters
                                  ? AppTheme.white
                                  : AppTheme.grey,
                            ),
                            onPressed: () => _showFilterModal(context),
                          ),
                        ),
                        if (keluhanProvider.hasActiveFilters)
                          Positioned(
                            top: 6,
                            right: 6,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: Colors.yellow,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),

              // Active filters summary
              if (keluhanProvider.hasActiveFilters) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.primaryRed.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.filter_alt,
                        size: 16,
                        color: AppTheme.primaryRed,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _getFilterSummary(keluhanProvider),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryRed,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      GestureDetector(
                        onTap: () {
                          keluhanProvider.clearFilters();
                        },
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: AppTheme.primaryRed,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showFilterModal(BuildContext context) {
    final keluhanProvider =
        Provider.of<KeluhanProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return KeluhanFilterModal(
          keyword: keluhanProvider.keyword,
          nomorTiket: keluhanProvider.nomorTiket,
          selectedKecamatan: keluhanProvider.selectedKecamatan,
          selectedKelurahan: keluhanProvider.selectedKelurahan,
          selectedStatus: keluhanProvider.selectedStatus,
          selectedKategori: keluhanProvider.selectedKategori,
          selectedTopik: keluhanProvider.selectedTopik,
          selectedRole: keluhanProvider.selectedRole, // Tambah selectedRole
          startDate: keluhanProvider.startDate,
          endDate: keluhanProvider.endDate,
          availableKecamatan: keluhanProvider.availableKecamatan,
          availableKelurahan: keluhanProvider.availableKelurahan,
          availableStatus: keluhanProvider.availableStatus,
          availableKategori: keluhanProvider.availableKategori,
          availableTopik: keluhanProvider.availableTopik,
          availableDateRange: keluhanProvider.availableDateRange,
          showRoleFilter:
              authProvider.isAdmin(), // Hanya tampil untuk admin/OPD
          onApply: ({
            keyword,
            nomorTiket,
            kecamatan,
            kelurahan,
            status,
            kategori,
            topik,
            role, // Tambah role parameter
            startDate,
            endDate,
          }) {
            keluhanProvider.applyFilter(
              keyword: keyword,
              nomorTiket: nomorTiket,
              kecamatan: kecamatan,
              kelurahan: kelurahan,
              status: status,
              kategori: kategori,
              topik: topik,
              role: authProvider.isAdmin()
                  ? role
                  : '', // Hanya gunakan role jika admin
              startDate: startDate,
              endDate: endDate,
            );
          },
        );
      },
    );
  }

  String _getFilterSummary(KeluhanProvider keluhanProvider) {
    List<String> activeFilters = [];

    if (keluhanProvider.keyword.isNotEmpty) {
      activeFilters.add('Kata kunci: "${keluhanProvider.keyword}"');
    }

    if (keluhanProvider.nomorTiket.isNotEmpty) {
      activeFilters.add('Nomor: "${keluhanProvider.nomorTiket}"');
    }

    if (keluhanProvider.selectedStatus.isNotEmpty) {
      activeFilters.add('Status: ${keluhanProvider.selectedStatus}');
    }

    if (keluhanProvider.selectedKecamatan.isNotEmpty) {
      activeFilters.add('Kecamatan: ${keluhanProvider.selectedKecamatan}');
    }

    if (keluhanProvider.selectedKelurahan.isNotEmpty) {
      activeFilters.add('Kelurahan: ${keluhanProvider.selectedKelurahan}');
    }

    if (keluhanProvider.selectedKategori.isNotEmpty) {
      activeFilters.add('Kategori: ${keluhanProvider.selectedKategori}');
    }

    if (keluhanProvider.selectedTopik.isNotEmpty) {
      activeFilters.add('Topik: ${keluhanProvider.selectedTopik}');
    }

    if (activeFilters.isEmpty) {
      return 'Filter aktif';
    }

    return activeFilters.join(', ');
  }
}
