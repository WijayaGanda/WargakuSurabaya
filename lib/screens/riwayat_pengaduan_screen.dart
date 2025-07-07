import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/keluhan_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/app_header.dart';
import '../widgets/keluhan_filter_modal.dart';
import '../models/keluhan_model.dart';

class RiwayatPengaduanScreen extends StatefulWidget {
  const RiwayatPengaduanScreen({super.key});

  @override
  State<RiwayatPengaduanScreen> createState() => _RiwayatPengaduanScreenState();
}

class _RiwayatPengaduanScreenState extends State<RiwayatPengaduanScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadKeluhanData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadKeluhanData() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final keluhanProvider =
        Provider.of<KeluhanProvider>(context, listen: false);

    if (authProvider.tokenMedcen != null) {
      await keluhanProvider.fetchKeluhanHistory(authProvider.tokenMedcen!);
    } else {
      keluhanProvider.clearError();
      await Future.delayed(Duration.zero);
      keluhanProvider.clearData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with back button
              AppHeader(
                title: 'Riwayat Pengaduan',
                subtitle: 'Pantau status dan histori pengaduan Anda',
                leadingIcon: Icons.arrow_back,
                onLeadingPressed: () => Navigator.of(context).pop(),
                showBookmark: false,
              ),

              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),

                      // Search and Filter Bar
                      _buildSearchAndFilterBar(),
                      const SizedBox(height: 16),

                      // Tab Bar
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.lightGrey.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          indicator: BoxDecoration(
                            color: AppTheme.primaryRed,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          indicatorSize: TabBarIndicatorSize.tab,
                          labelColor: AppTheme.white,
                          unselectedLabelColor: AppTheme.grey,
                          labelStyle: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          tabs: const [
                            Tab(text: 'Semua'),
                            Tab(text: 'Proses'),
                            Tab(text: 'Selesai'),
                            Tab(text: 'Ditolak'),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Content
                      Expanded(
                        child: Consumer2<KeluhanProvider, AuthProvider>(
                          builder:
                              (context, keluhanProvider, authProvider, child) {
                            if (keluhanProvider.isLoading) {
                              return const LoadingWidget(
                                message: 'Memuat riwayat pengaduan...',
                              );
                            }

                            // Check if tokenMedcen is available
                            if (authProvider.tokenMedcen == null) {
                              return _buildTokenNotAvailableWidget();
                            }

                            if (keluhanProvider.errorMessage != null) {
                              return _buildErrorWidget(
                                  keluhanProvider.errorMessage!);
                            }

                            return TabBarView(
                              controller: _tabController,
                              children: [
                                _buildKeluhanList(keluhanProvider.keluhanList),
                                _buildKeluhanList(keluhanProvider
                                    .getKeluhanByStatus('proses')),
                                _buildKeluhanList(keluhanProvider
                                    .getKeluhanByStatus('selesai')),
                                _buildKeluhanList(keluhanProvider
                                    .getKeluhanByStatus('ditolak')),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTokenNotAvailableWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.security_outlined,
              size: 80,
              color: AppTheme.grey.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            const Text(
              'Token Tidak Tersedia',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Silakan login ulang untuk mengakses fitur riwayat pengaduan',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Kembali',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: Colors.red.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            const Text(
              'Terjadi Kesalahan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _loadKeluhanData,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Coba Lagi',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeluhanList(List<KeluhanModel> keluhanList) {
    if (keluhanList.isEmpty) {
      return _buildEmptyWidget();
    }

    return RefreshIndicator(
      onRefresh: _loadKeluhanData,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: keluhanList.length,
        itemBuilder: (context, index) {
          final keluhan = keluhanList[index];
          return _buildKeluhanCard(keluhan);
        },
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 80,
              color: AppTheme.grey.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 16),
            const Text(
              'Belum Ada Pengaduan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Anda belum memiliki riwayat pengaduan pada kategori ini',
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.grey,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKeluhanCard(KeluhanModel keluhan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: Border.all(
          color: AppTheme.lightGrey.withValues(alpha: 0.5),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () => _showKeluhanDetail(keluhan),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(20),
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
                            color: AppTheme.primaryRed.withValues(alpha: 0.1),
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

              const SizedBox(height: 16),

              // Konten keluhan
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  keluhan.keluhan,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.darkGrey,
                    height: 1.5,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const SizedBox(height: 16),

              // Detail lokasi dan instansi
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.blue.withValues(alpha: 0.2),
                    width: 1,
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
                    const SizedBox(height: 8),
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

              const SizedBox(height: 12),

              // Topik dan kategori
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      keluhan.topik,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryRed,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.grey.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      keluhan.kategori,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showKeluhanDetail(KeluhanModel keluhan) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildKeluhanDetailSheet(keluhan),
    );
  }

  Widget _buildKeluhanDetailSheet(KeluhanModel keluhan) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            width: 50,
            height: 5,
            margin: const EdgeInsets.symmetric(vertical: 15),
            decoration: BoxDecoration(
              color: AppTheme.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(3),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Detail Pengaduan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGrey,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(
                    Icons.close,
                    color: AppTheme.grey,
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailSection('Nomor Pengaduan', keluhan.name),
                  _buildDetailSection('Tanggal', keluhan.tanggalKeluhan),
                  _buildDetailSection('Status', keluhan.statusText,
                      isStatus: true, statusColor: keluhan.statusColor),
                  const SizedBox(height: 20),
                  _buildDetailSection('Isi Pengaduan', keluhan.keluhan,
                      isContent: true),
                  const SizedBox(height: 20),
                  _buildDetailSection('Topik', keluhan.topik),
                  _buildDetailSection('Kategori', keluhan.kategori),
                  _buildDetailSection('Instansi', keluhan.instansi),
                  const SizedBox(height: 20),
                  _buildDetailSection('Lokasi',
                      '${keluhan.alamat}\n${keluhan.kelurahan}, ${keluhan.kecamatan}',
                      isContent: true),
                  const SizedBox(height: 20),
                  _buildDetailSection('Nama Pelapor', keluhan.namaAuthor),
                  _buildDetailSection('NIK', keluhan.nik),
                  _buildDetailSection('Telepon', keluhan.telepon),
                  _buildDetailSection('Email', keluhan.email),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String label, String value,
      {bool isStatus = false, Color? statusColor, bool isContent = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: AppTheme.grey,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          if (isStatus)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: statusColor?.withValues(alpha: 0.1) ??
                    AppTheme.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: statusColor ?? AppTheme.grey,
                  width: 1.5,
                ),
              ),
              child: Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: statusColor ?? AppTheme.grey,
                ),
              ),
            )
          else if (isContent)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.lightGrey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.lightGrey,
                  width: 1,
                ),
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.darkGrey,
                  height: 1.5,
                ),
              ),
            )
          else
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.darkGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchAndFilterBar() {
    return Consumer<KeluhanProvider>(
      builder: (context, keluhanProvider, child) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Cari pengaduan...',
                        hintStyle: const TextStyle(color: AppTheme.grey),
                        prefixIcon:
                            const Icon(Icons.search, color: AppTheme.grey),
                        filled: true,
                        fillColor: AppTheme.lightGrey,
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
                        keluhanProvider.applyFilter(keyword: value);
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
                          : AppTheme.lightGrey,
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
                          keluhanProvider.filterSummary,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.primaryRed,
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
          startDate: keluhanProvider.startDate,
          endDate: keluhanProvider.endDate,
          availableKecamatan: keluhanProvider.availableKecamatan,
          availableKelurahan: keluhanProvider.availableKelurahan,
          availableStatus: keluhanProvider.availableStatus,
          availableKategori: keluhanProvider.availableKategori,
          availableTopik: keluhanProvider.availableTopik,
          availableDateRange:
              keluhanProvider.availableDateRange, // Tambahkan parameter ini
          onApply: ({
            keyword,
            nomorTiket,
            kecamatan,
            kelurahan,
            status,
            kategori,
            topik,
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
              startDate: startDate,
              endDate: endDate,
            );
          },
        );
      },
    );
  }
}
