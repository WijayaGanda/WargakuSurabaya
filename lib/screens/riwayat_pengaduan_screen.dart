import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:io';
import 'dart:async';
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
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  File? _selectedImage;

  // Timer untuk auto-refresh chat
  Timer? _chatRefreshTimer;
  int? _currentKeluhanId;
  bool _isInTanggapanTab = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadKeluhanData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    _messageController.dispose();
    _chatRefreshTimer?.cancel();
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
    // Clear previous data before showing new detail
    final keluhanProvider =
        Provider.of<KeluhanProvider>(context, listen: false);
    keluhanProvider.clearKeluhanDetail();
    keluhanProvider.clearTanggapan();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildKeluhanDetailSheet(keluhan),
    ).then((_) {
      // Cleanup when modal is closed
      _stopChatAutoRefresh();
      keluhanProvider.clearNewMessagesNotification();
    });
  }

  Widget _buildKeluhanDetailSheet(KeluhanModel keluhan) {
    return DefaultTabController(
      length: 2,
      child: Builder(
        builder: (context) {
          final tabController = DefaultTabController.of(context);

          // Listen to tab changes
          tabController.addListener(() {
            if (tabController.index == 1) {
              // Tab Tanggapan - start auto-refresh
              _startChatAutoRefresh(keluhan.id);
            } else {
              // Tab Detail - stop auto-refresh
              _stopChatAutoRefresh();
            }
          });

          return Container(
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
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
                            const SizedBox(height: 8),
                            Consumer<KeluhanProvider>(
                              builder: (context, provider, child) {
                                final detail = provider.keluhanDetail;
                                if (detail != null) {
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(detail.status)
                                          .withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: _getStatusColor(detail.status)
                                            .withValues(alpha: 0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      detail.status,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _getStatusColor(detail.status),
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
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
                          onPressed: () {
                            _stopChatAutoRefresh();
                            Navigator.pop(context);
                          },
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
                    tabs: [
                      const Tab(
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
                            const Icon(Icons.chat_bubble_outline_rounded,
                                size: 18),
                            const SizedBox(width: 8),
                            const Text('Diskusi'),
                            const SizedBox(width: 8),
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Colors.green,
                                shape: BoxShape.circle,
                              ),
                            ),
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
          );
        },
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
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section: Informasi Umum
              _buildSectionHeader('Informasi'),
              _buildDetailSection('Instansi Perangkat Daerah', detail.instansi),
              _buildDetailSection('Nama Warga', detail.namaAuthor),
              _buildDetailSection('Kategori Pengaduan', detail.kategori),
              _buildDetailSection('Nomor Telepon', detail.telepon),
              _buildDetailSection('Topik Pengaduan', detail.topik),
              _buildDetailSection('Alamat Email', detail.email),

              // Section: Isi Pengaduan
              _buildSectionHeader('Isi Pengaduan'),
              _buildDetailSection('Deskripsi', detail.keluhan, isContent: true),

              // Section: Lokasi Kejadian
              _buildSectionHeader('Lokasi Kejadian'),
               if (detail.koordinat.isNotEmpty) ...[
                // _buildDetailSection('Koordinat', detail.koordinat),
                // Tambahkan peta di sini
                _buildMapWidget(detail),
              ],
              _buildDetailSection('Alamat Lengkap',
                  '${detail.alamat}\n${detail.kelurahan}, ${detail.kecamatan}',
                  isContent: true),
              _buildDetailSection('Kecamatan ', detail.kecamatan),
              _buildDetailSection('Kelurahan ', detail.kelurahan),
             

              if (detail.foto.isNotEmpty) ...[
                const SizedBox(height: 12),
                _buildSectionHeader('Lampiran'),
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

              // Delete button (only show if status is BELUM DITANGGAPI)
              if (keluhanProvider.canDeleteKeluhan(detail.status)) ...[
                const SizedBox(height: 24),
                _buildDeleteKeluhanButton(keluhan, keluhanProvider),
              ],

              // Complete button (only show if status is SUDAH DITINDAKLANJUTI)
              if (keluhanProvider.canCompleteKeluhan(detail.status)) ...[
                const SizedBox(height: 24),
                _buildCompleteKeluhanButton(keluhan, keluhanProvider),
              ],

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
        // Show notification for new messages
        if (keluhanProvider.hasNewMessages) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Row(
                  children: [
                    Icon(Icons.message, color: Colors.white, size: 20),
                    SizedBox(width: 8),
                    Text('Ada tanggapan baru dari admin!'),
                  ],
                ),
                backgroundColor: Colors.green,
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: 'OK',
                  textColor: Colors.white,
                  onPressed: () {
                    keluhanProvider.clearNewMessagesNotification();
                  },
                ),
              ),
            );
            keluhanProvider.clearNewMessagesNotification();
          });
        }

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
          );
        }

        final tanggapanList = keluhanProvider.tanggapanList;
        if (tanggapanList.isEmpty) {
          // Load tanggapan if not yet loaded
          if (!keluhanProvider.hasTanggapanLoaded) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _loadTanggapanChat(keluhan.id);
            });
          }

          if (!keluhanProvider.isTanggapanLoading) {
            return Column(
              children: [
                Expanded(
                  child: Container(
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
                  ),
                ),
                if (keluhan.status.toLowerCase() != 'selesai')
                  _buildChatInput(keluhan, keluhanProvider),
              ],
            );
          }

          return const Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
            ),
          );
        }

        // Auto scroll to bottom after messages are loaded
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }

          // Start auto-refresh for chat when messages are loaded
          if (!_isInTanggapanTab) {
            _startChatAutoRefresh(keluhan.id);
          }
        });

        return Column(
          children: [
            Expanded(
              child: Container(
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
                child: Builder(
                  builder: (context) {
                    debugPrint(
                        'UI will render ${tanggapanList.length} chat items');
                    return ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 24, vertical: 16),
                      itemCount: tanggapanList.length,
                      itemBuilder: (context, index) {
                        final tanggapan = tanggapanList[index];

                        // Debug print untuk setiap item yang ditampilkan
                        debugPrint(
                            'UI rendering tanggapan $index: ${tanggapan.tanggapan} - User: ${tanggapan.user}');

                        // Jika instansi tidak null/kosong = dari OPD, jika null = dari user
                        final isFromOPD = tanggapan.instansi != null &&
                            tanggapan.instansi!.isNotEmpty;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 20),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (isFromOPD) ...[
                                // Chat from OPD (left side)
                                Expanded(
                                  child: _buildChatBubble(
                                      context, tanggapan, isFromOPD),
                                ),
                                const SizedBox(width: 60),
                              ] else ...[
                                // Chat from user (right side)
                                const SizedBox(width: 60),
                                Expanded(
                                  child: _buildChatBubble(
                                      context, tanggapan, isFromOPD),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
            if (keluhan.status.toLowerCase() != 'selesai')
              _buildChatInput(keluhan, keluhanProvider),
          ],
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

            // Show image if available
            if (tanggapan.hasFoto && tanggapan.fotoUrl != null) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  tanggapan.fotoUrl!,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppTheme.lightGrey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: CircularProgressIndicator(
                          value: loadingProgress.expectedTotalBytes != null
                              ? loadingProgress.cumulativeBytesLoaded /
                                  loadingProgress.expectedTotalBytes!
                              : null,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            isFromOPD ? AppTheme.grey : AppTheme.primaryRed,
                          ),
                        ),
                      ),
                    );
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      width: double.infinity,
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppTheme.lightGrey.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.broken_image,
                            color: AppTheme.grey.withValues(alpha: 0.7),
                            size: 32,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Gagal memuat gambar',
                            style: TextStyle(
                              color: AppTheme.grey.withValues(alpha: 0.7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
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

  // Start auto-refresh timer untuk chat
  void _startChatAutoRefresh(int keluhanId) {
    _currentKeluhanId = keluhanId;
    _isInTanggapanTab = true;

    // Cancel existing timer
    _chatRefreshTimer?.cancel();

    // Start new timer - refresh every 30 seconds
    _chatRefreshTimer = Timer.periodic(const Duration(seconds: 60), (timer) {
      if (_isInTanggapanTab && _currentKeluhanId == keluhanId && mounted) {
        debugPrint('Auto-refreshing chat for keluhan ID: $keluhanId');
        _loadTanggapanChat(keluhanId);
      }
    });

    debugPrint('Started auto-refresh for keluhan ID: $keluhanId');
  }

  // Stop auto-refresh timer
  void _stopChatAutoRefresh() {
    _isInTanggapanTab = false;
    _chatRefreshTimer?.cancel();
    _chatRefreshTimer = null;
    debugPrint('Stopped chat auto-refresh');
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
              fontSize: 14,
              color: AppTheme.black,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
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
                  fontSize: 13,
                  color: AppTheme.grey,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMapWidget(dynamic detail) {
    // Parse koordinat dari string "lat, lng"
    if (detail.koordinat.isEmpty) {
      return const SizedBox.shrink();
    }

    try {
      final koordinatParts = detail.koordinat.split(',');
      if (koordinatParts.length != 2) {
        return const SizedBox.shrink();
      }

      final double lat = double.parse(koordinatParts[0].trim());
      final double lng = double.parse(koordinatParts[1].trim());

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lokasi di Peta',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.grey,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 200,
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
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(lat, lng),
                  zoom: 16.0,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('pengaduan_location'),
                    position: LatLng(lat, lng),
                    infoWindow: InfoWindow(
                      title: 'Lokasi Pengaduan',
                      snippet: '${detail.kelurahan}, ${detail.kecamatan}',
                    ),
                  ),
                },
                mapType: MapType.normal,
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                scrollGesturesEnabled: true,
                zoomGesturesEnabled: true,
                tiltGesturesEnabled: true,
                rotateGesturesEnabled: true,
                compassEnabled: true,
                mapToolbarEnabled: false,
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      );
    } catch (e) {
      return const SizedBox.shrink();
    }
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

  Widget _buildChatInput(
      KeluhanModel keluhan, KeluhanProvider keluhanProvider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: AppTheme.lightGrey.withValues(alpha: 0.5),
            width: 1,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Show selected image preview
            if (_selectedImage != null)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(
                        _selectedImage!,
                        width: double.infinity,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedImage = null;
                          });
                        },
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.red.withValues(alpha: 0.8),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Input row
            Row(
              children: [
                // Image picker button
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: keluhanProvider.isSendingMessage
                        ? AppTheme.grey.withValues(alpha: 0.3)
                        : AppTheme.primaryRed.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: keluhanProvider.isSendingMessage
                          ? AppTheme.grey.withValues(alpha: 0.5)
                          : AppTheme.primaryRed.withValues(alpha: 0.3),
                    ),
                  ),
                  child: IconButton(
                    onPressed: keluhanProvider.isSendingMessage
                        ? null
                        : () => _pickImage(),
                    icon: Icon(
                      Icons.image,
                      color: keluhanProvider.isSendingMessage
                          ? AppTheme.grey
                          : AppTheme.primaryRed,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Text input
                Expanded(
                  child: ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _messageController,
                    builder: (context, value, child) {
                      return TextField(
                        controller: _messageController,
                        enabled: !keluhanProvider.isSendingMessage,
                        maxLines: null,
                        decoration: InputDecoration(
                          hintText: keluhanProvider.isSendingMessage
                              ? 'Mengirim pesan...'
                              : 'Tulis tanggapan...',
                          hintStyle: TextStyle(
                            color: AppTheme.grey.withValues(alpha: 0.7),
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: keluhanProvider.isSendingMessage
                              ? AppTheme.lightGrey.withValues(alpha: 0.3)
                              : AppTheme.lightGrey.withValues(alpha: 0.5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        style: TextStyle(
                          color: keluhanProvider.isSendingMessage
                              ? AppTheme.grey
                              : AppTheme.darkGrey,
                          fontSize: 14,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),

                // Send button
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _messageController,
                  builder: (context, value, child) {
                    final hasText = value.text.trim().isNotEmpty;
                    final canSend = hasText || _selectedImage != null;

                    return Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: keluhanProvider.isSendingMessage
                            ? null
                            : canSend
                                ? AppTheme.primaryGradient
                                : null,
                        color: keluhanProvider.isSendingMessage
                            ? AppTheme.grey.withValues(alpha: 0.3)
                            : !canSend
                                ? AppTheme.grey.withValues(alpha: 0.3)
                                : null,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: IconButton(
                        onPressed: keluhanProvider.isSendingMessage
                            ? null
                            : canSend
                                ? () => _sendMessage(keluhan, keluhanProvider)
                                : null,
                        icon: keluhanProvider.isSendingMessage
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppTheme.grey.withValues(alpha: 0.7),
                                  ),
                                ),
                              )
                            : Icon(
                                Icons.send,
                                color: canSend
                                    ? Colors.white
                                    : AppTheme.grey.withValues(alpha: 0.7),
                                size: 20,
                              ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        maxHeight: 1080,
        imageQuality: 85,
      );

      if (image != null) {
        final file = File(image.path);
        final fileSize = await file.length();

        // Check file size (max 1MB)
        if (fileSize > 1024 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Ukuran gambar tidak boleh lebih dari 1MB'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        setState(() {
          _selectedImage = file;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memilih gambar'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _sendMessage(
      KeluhanModel keluhan, KeluhanProvider keluhanProvider) async {
    final message = _messageController.text.trim();

    if (message.isEmpty && _selectedImage == null) {
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    if (authProvider.tokenMedcen == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sesi telah berakhir, silakan login kembali'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      debugPrint(
          'Sending message: "$message" with image: ${_selectedImage?.path}');
      final success = await keluhanProvider.sendBalasChat(
        tokenMedcen: authProvider.tokenMedcen!,
        tanggapan: message,
        keluhanId: keluhan.id,
        fotoPath: _selectedImage?.path,
      );

      debugPrint('Send message result: $success');

      if (success) {
        // Clear input
        _messageController.clear();
        setState(() {
          _selectedImage = null;
        });

        // Auto scroll to bottom after sending message
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scrollController.hasClients) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });

        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pesan berhasil dikirim'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text(keluhanProvider.errorMessage ?? 'Gagal mengirim pesan'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terjadi kesalahan saat mengirim pesan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildDeleteKeluhanButton(
      KeluhanModel keluhan, KeluhanProvider keluhanProvider) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: ElevatedButton(
        onPressed: keluhanProvider.isDeletingKeluhan
            ? null
            : () => _showDeleteConfirmation(keluhan, keluhanProvider),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
        ),
        child: keluhanProvider.isDeletingKeluhan
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.delete_outline, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Hapus Keluhan',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _showDeleteConfirmation(
      KeluhanModel keluhan, KeluhanProvider keluhanProvider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 28),
              SizedBox(width: 12),
              Text('Konfirmasi Hapus'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apakah Anda yakin ingin menghapus keluhan ini?',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ID: ${keluhan.id}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      keluhan.keluhan.length > 50
                          ? '${keluhan.keluhan.substring(0, 50)}...'
                          : keluhan.keluhan,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Tindakan ini tidak dapat dibatalkan.',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: AppTheme.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteKeluhan(keluhan, keluhanProvider);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Hapus',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteKeluhan(
      KeluhanModel keluhan, KeluhanProvider keluhanProvider) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.tokenMedcen == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi telah berakhir, silakan login kembali'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      final success = await keluhanProvider.deleteKeluhan(
        tokenMedcen: authProvider.tokenMedcen!,
        keluhanId: keluhan.id,
      );

      if (mounted) {
        if (success) {
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Keluhan berhasil dihapus'),
              backgroundColor: Colors.green,
            ),
          );

          // Close modal after successful delete and refresh
          Navigator.of(context).pop();
        } else {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  keluhanProvider.errorMessage ?? 'Gagal menghapus keluhan'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terjadi kesalahan saat menghapus keluhan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showCompleteConfirmation(
      KeluhanModel keluhan, KeluhanProvider keluhanProvider) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle_outline, color: Colors.green, size: 28),
              SizedBox(width: 12),
              Text(
                'Selesaikan Laporan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Apakah Anda yakin ingin menyelesaikan laporan ini?',
                style: TextStyle(
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Laporan yang sudah diselesaikan tidak dapat diubah lagi.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: AppTheme.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _completeKeluhan(keluhan, keluhanProvider);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text(
                'Selesaikan',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _completeKeluhan(
      KeluhanModel keluhan, KeluhanProvider keluhanProvider) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    if (authProvider.tokenMedcen == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sesi telah berakhir, silakan login kembali'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      final success = await keluhanProvider.completeKeluhan(
        tokenMedcen: authProvider.tokenMedcen!,
        keluhanId: keluhan.id,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Laporan berhasil diselesaikan'),
              backgroundColor: Colors.green,
            ),
          );
          // Close the modal after successful completion
          Navigator.of(context).pop();
        } else {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Gagal'),
              content: Text(keluhanProvider.errorMessage ??
                  'Gagal menyelesaikan laporan'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Terjadi kesalahan saat menyelesaikan laporan'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildCompleteKeluhanButton(
      KeluhanModel keluhan, KeluhanProvider keluhanProvider) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 24),
      child: ElevatedButton(
        onPressed: keluhanProvider.isCompletingKeluhan
            ? null
            : () => _showCompleteConfirmation(keluhan, keluhanProvider),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ),
        ),
        child: keluhanProvider.isCompletingKeluhan
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Selesaikan Laporan',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
