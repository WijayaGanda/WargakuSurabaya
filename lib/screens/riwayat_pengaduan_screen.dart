import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/keluhan_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/app_header.dart';
import '../widgets/keluhan_filter_modal.dart';
import '../models/keluhan_model.dart';
import '../models/tanggapan_model.dart';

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
    return DefaultTabController(
      length: 2,
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 20,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              width: 60,
              height: 6,
              margin: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                color: AppTheme.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(3),
              ),
            ),

            // Header dengan close button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Detail Pengaduan',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkGrey,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          keluhan.name,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppTheme.grey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.lightGrey.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppTheme.grey,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Divider
            Container(
              height: 1,
              margin: const EdgeInsets.symmetric(horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.lightGrey.withValues(alpha: 0.1),
                    AppTheme.lightGrey,
                    AppTheme.lightGrey.withValues(alpha: 0.1),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // TabBar dengan design yang lebih modern
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppTheme.lightGrey.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.lightGrey.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryRed.withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: Colors.white,
                unselectedLabelColor: AppTheme.grey,
                labelStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
                indicatorSize: TabBarIndicatorSize.tab,
                dividerColor: Colors.transparent,
                tabs: const [
                  Tab(
                    height: 44,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.info_outline_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Detail'),
                      ],
                    ),
                  ),
                  Tab(
                    height: 44,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat_bubble_outline_rounded, size: 18),
                        SizedBox(width: 8),
                        Text('Tanggapan'),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // TabBarView
            Expanded(
              child: TabBarView(
                children: [
                  _buildDetailTab(keluhan),
                  _buildTanggapanTab(keluhan),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTab(KeluhanModel keluhan) {
    return Consumer<KeluhanProvider>(
      builder: (context, keluhanProvider, child) {
        if (keluhanProvider.isDetailLoading) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.lightGrey.withValues(alpha: 0.1),
                  AppTheme.lightGrey.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryRed.withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
                      strokeWidth: 3,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Memuat detail...',
                    style: TextStyle(
                      color: AppTheme.grey,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (keluhanProvider.detailErrorMessage != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 64,
                  color: AppTheme.grey.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  keluhanProvider.detailErrorMessage!,
                  style: const TextStyle(
                    color: AppTheme.grey,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _loadKeluhanDetail(keluhan.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryRed,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        final detail = keluhanProvider.keluhanDetail;
        if (detail == null) {
          // Load detail if not yet loaded
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadKeluhanDetail(keluhan.id);
          });
          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section: Informasi Umum
              _buildSectionHeader('Informasi Umum'),
              _buildDetailSection('Nomor Pengaduan', detail.name),
              _buildDetailSection('Tanggal', detail.tanggalKeluhan),
              _buildDetailSection('Status', detail.status,
                  isStatus: true, statusColor: _getStatusColor(detail.status)),

              const SizedBox(height: 12),

              // Section: Isi Pengaduan
              _buildSectionHeader('Isi Pengaduan'),
              _buildDetailSection('Deskripsi', detail.keluhan, isContent: true),

              const SizedBox(height: 12),

              // Section: Kategori & Lokasi
              _buildSectionHeader('Kategori & Lokasi'),
              _buildDetailSection('Topik', detail.topik),
              _buildDetailSection('Kategori', detail.kategori),
              _buildDetailSection('Instansi', detail.instansi),
              _buildDetailSection('Lokasi',
                  '${detail.alamat}\n${detail.kelurahan}, ${detail.kecamatan}',
                  isContent: true),
              if (detail.koordinat.isNotEmpty) ...[
                _buildDetailSection('Koordinat', detail.koordinat),
              ],

              if (detail.foto.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildSectionHeader('Dokumentasi'),
                const SizedBox(height: 10),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      detail.foto,
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => Container(
                        width: double.infinity,
                        height: 220,
                        decoration: BoxDecoration(
                          color: AppTheme.lightGrey.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.image_not_supported_rounded,
                              color: AppTheme.grey,
                              size: 48,
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Gagal memuat gambar',
                              style: TextStyle(
                                color: AppTheme.grey,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],

              const SizedBox(height: 12),

              // Section: Informasi Pelapor
              _buildSectionHeader('Informasi Pelapor'),
              _buildDetailSection('Nama Pelapor', detail.namaAuthor),
              _buildDetailSection('NIK', detail.nik),
              _buildDetailSection('Telepon', detail.telepon),
              _buildDetailSection('Email', detail.email),

              const SizedBox(height: 40),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTanggapanTab(KeluhanModel keluhan) {
    return Consumer<KeluhanProvider>(
      builder: (context, keluhanProvider, child) {
        if (keluhanProvider.isTanggapanLoading) {
          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppTheme.lightGrey.withValues(alpha: 0.1),
                  AppTheme.lightGrey.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primaryRed.withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
                      strokeWidth: 3,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Memuat tanggapan...',
                    style: TextStyle(
                      color: AppTheme.grey,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (keluhanProvider.tanggapanErrorMessage != null) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.chat_bubble_outline,
                  size: 64,
                  color: AppTheme.grey.withValues(alpha: 0.5),
                ),
                const SizedBox(height: 16),
                Text(
                  keluhanProvider.tanggapanErrorMessage!,
                  style: const TextStyle(
                    color: AppTheme.grey,
                    fontSize: 16,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => _loadTanggapanChat(keluhan.id),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryRed,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        final tanggapanList = keluhanProvider.tanggapanList;
        if (tanggapanList.isEmpty) {
          // Load tanggapan if not yet loaded
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _loadTanggapanChat(keluhan.id);
          });

          if (!keluhanProvider.isTanggapanLoading) {
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.lightGrey.withValues(alpha: 0.1),
                    AppTheme.lightGrey.withValues(alpha: 0.05),
                  ],
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppTheme.grey.withValues(alpha: 0.2),
                            AppTheme.grey.withValues(alpha: 0.1),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 40,
                        color: AppTheme.grey.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Belum ada tanggapan',
                      style: TextStyle(
                        color: AppTheme.grey,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tanggapan akan muncul di sini ketika\npetugas merespon pengaduan Anda',
                      style: TextStyle(
                        color: AppTheme.grey,
                        fontSize: 14,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            );
          }

          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.lightGrey.withValues(alpha: 0.1),
                AppTheme.lightGrey.withValues(alpha: 0.05),
              ],
            ),
          ),
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            itemCount: tanggapanList.length,
            itemBuilder: (context, index) {
              final tanggapan = tanggapanList[index];
              // Jika instansi tidak null/kosong = dari OPD, jika null = dari user
              final isFromOPD =
                  tanggapan.instansi != null && tanggapan.instansi!.isNotEmpty;

              return Padding(
                padding: const EdgeInsets.only(bottom: 20),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (isFromOPD) ...[
                      // Chat from OPD (left side)
                      Expanded(
                        child: _buildChatBubble(context, tanggapan, isFromOPD),
                      ),
                      const SizedBox(width: 60),
                    ] else ...[
                      // Chat from user (right side)
                      const SizedBox(width: 60),
                      Expanded(
                        child: _buildChatBubble(context, tanggapan, isFromOPD),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildChatBubble(
      BuildContext context, TanggapanModel tanggapan, bool isFromOPD) {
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
                        ? const LinearGradient(
                            colors: [AppTheme.darkGrey, AppTheme.grey],
                          )
                        : AppTheme.primaryGradient,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isFromOPD
                        ? Icons.support_agent_rounded
                        : Icons.person_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      String senderName;
                      if (isFromOPD) {
                        // Pesan dari OPD - tampilkan nama petugas dan instansi
                        senderName =
                            '${tanggapan.user ?? 'Petugas'} - ${tanggapan.instansi}';
                      } else {
                        // Pesan dari user - ambil nama dari AuthProvider atau fallback
                        senderName =
                            authProvider.user?.nama ?? tanggapan.user ?? 'Anda';
                      }

                      return Text(
                        senderName,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: isFromOPD
                              ? AppTheme.darkGrey
                              : AppTheme.primaryRed,
                        ),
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
                              AppTheme.darkGrey.withValues(alpha: 0.15),
                              AppTheme.darkGrey.withValues(alpha: 0.1),
                            ],
                          )
                        : LinearGradient(
                            colors: [
                              AppTheme.primaryRed.withValues(alpha: 0.25),
                              AppTheme.primaryRed.withValues(alpha: 0.15),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isFromOPD ? 'OPD' : 'USER',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color:
                          isFromOPD ? AppTheme.darkGrey : AppTheme.primaryRed,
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'diproses':
        return Colors.blue;
      case 'selesai':
        return Colors.green;
      case 'ditolak':
        return Colors.red;
      default:
        return AppTheme.grey;
    }
  }

  void _loadKeluhanDetail(int keluhanId) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final keluhanProvider =
        Provider.of<KeluhanProvider>(context, listen: false);

    if (authProvider.tokenMedcen != null) {
      keluhanProvider.fetchKeluhanDetail(authProvider.tokenMedcen!, keluhanId);
    }
  }

  void _loadTanggapanChat(int keluhanId) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final keluhanProvider =
        Provider.of<KeluhanProvider>(context, listen: false);

    if (authProvider.tokenMedcen != null) {
      keluhanProvider.fetchTanggapanChat(authProvider.tokenMedcen!, keluhanId);
    }
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16, top: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 20,
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkGrey,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailSection(String label, String value,
      {bool isStatus = false, Color? statusColor, bool isContent = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppTheme.grey,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          if (isStatus)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    (statusColor ?? AppTheme.grey).withValues(alpha: 0.1),
                    (statusColor ?? AppTheme.grey).withValues(alpha: 0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: statusColor ?? AppTheme.grey,
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color:
                        (statusColor ?? AppTheme.grey).withValues(alpha: 0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: statusColor ?? AppTheme.grey,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: statusColor ?? AppTheme.grey,
                    ),
                  ),
                ],
              ),
            )
          else if (isContent)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.lightGrey.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppTheme.lightGrey.withValues(alpha: 0.5),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.darkGrey,
                  height: 1.6,
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          else
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppTheme.darkGrey,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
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
