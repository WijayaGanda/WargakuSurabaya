import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:io';
import 'dart:async';
import '../utils/app_theme.dart';
import '../utils/image_utils.dart';
import '../utils/map_widget_utils.dart';
import '../providers/keluhan_provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/app_header.dart';
import '../widgets/keluhan_detail/keluhan_card_widget.dart';
import '../widgets/keluhan_detail/chat_input_widget.dart';
import '../widgets/keluhan_detail/search_and_filter_widget.dart';
import '../widgets/keluhan_detail/empty_state_widget.dart';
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
                      const SearchAndFilterBarWidget(),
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
    return EmptyStateWidget.tokenNotAvailable();
  }

  Widget _buildErrorWidget(String message) {
    return EmptyStateWidget.error(
      message: message,
      onRetry: _loadKeluhanData,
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
    return EmptyStateWidget.noKeluhanFound();
  }

  Widget _buildKeluhanCard(KeluhanModel keluhan) {
    return KeluhanCardWidget(
      keluhan: keluhan,
      onTap: () => _showKeluhanDetail(keluhan),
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
              _buildDetailSection('Nama Warga', detail.displayName),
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
                ImageUtils.buildZoomableImage(
                  imageUrl: detail.foto,
                  onTap: () =>
                      ImageUtils.showImageFullscreen(context, detail.foto),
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
                  ChatInputWidget(
                    keluhan: keluhan,
                    keluhanProvider: keluhanProvider,
                    messageController: _messageController,
                    selectedImage: _selectedImage,
                    onImageSelected: (image) {
                      setState(() {
                        _selectedImage = image;
                      });
                    },
                    onSendMessage: () => _sendMessage(keluhan, keluhanProvider),
                  ),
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
              ChatInputWidget(
                keluhan: keluhan,
                keluhanProvider: keluhanProvider,
                messageController: _messageController,
                selectedImage: _selectedImage,
                onImageSelected: (image) {
                  setState(() {
                    _selectedImage = image;
                  });
                },
                onSendMessage: () => _sendMessage(keluhan, keluhanProvider),
              ),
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
          // Tombol Share dan Buka Maps menggunakan utility
          MapWidgetUtils.buildMapActionButtons(
            context: context,
            lat: lat,
            lng: lng,
            detail: detail,
          ),
        ],
      );
    } catch (e) {
      return const SizedBox.shrink();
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
