import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:io';
import 'dart:async';
import '../utils/app_theme.dart';
import '../utils/image_utils.dart';
import '../providers/keluhan_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/app_header.dart';
import '../widgets/keluhan_detail/keluhan_card_widget.dart';
import '../widgets/keluhan_detail/chat_bubble_widget.dart';
import '../widgets/keluhan_detail/search_and_filter_widget.dart';
import '../widgets/keluhan_detail/empty_state_widget.dart';
import '../widgets/keluhan_detail/floating_chat_modal.dart';
import '../widgets/keluhan_detail/detail_section_widget.dart';
import '../widgets/keluhan_detail/section_header_widget.dart';
import '../widgets/keluhan_detail/map_widget.dart';
import '../widgets/keluhan_detail/action_buttons_widget.dart';
import '../models/keluhan_model.dart';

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
    _tabController = TabController(length: 5, vsync: this);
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
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  return AppHeader(
                    title: 'Riwayat Pengaduan',
                    subtitle: 'Pantau status dan histori pengaduan Anda',
                    leadingIcon: Icons.arrow_back,
                    onLeadingPressed: () {
                      // Special handling untuk OPD user - navigate ke profil via MainScreen
                      if (authProvider.isLoggedIn && authProvider.isAdmin()) {
                        debugPrint(
                            '🔙 OPD user clicking back - navigating to profil');
                        Navigator.of(context).pushNamedAndRemoveUntil(
                          '/',
                          (route) => false,
                          arguments: {'initialPage': 'profil'},
                        );
                      } else {
                        debugPrint('🔙 Regular user clicking back - doing pop');
                        Navigator.of(context).pop();
                      }
                    },
                    showBookmark: false,
                    isLoggedIn: authProvider.isLoggedIn,
                  );
                },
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
                        margin: const EdgeInsets.symmetric(horizontal: 15),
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
                            Tab(text: 'Masuk'),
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
                                    .getKeluhanByStatus('masuk')),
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
    return Padding(
      padding: const EdgeInsets.only(bottom: 8), // Kurangi margin antar card
      child: KeluhanCardWidget(
        keluhan: keluhan,
        onTap: () => _showKeluhanDetail(keluhan),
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

          return SafeArea(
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
                              Text('Diskusi'),
                              SizedBox(width: 8),
                              // Container(
                              //   width: 6,
                              //   height: 6,
                              //   decoration: const BoxDecoration(
                              //     color: Colors.green,
                              //     shape: BoxShape.circle,
                              //   ),
                              // ),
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
              const SectionHeaderWidget(title: 'Informasi'),
              DetailSectionWidget(
                  label: 'Instansi Perangkat Daerah', value: detail.instansi),
              DetailSectionWidget(
                  label: 'Kategori Pengaduan', value: detail.kategori),
              DetailSectionWidget(
                  label: 'Topik Pengaduan', value: detail.topik),
              DetailSectionWidget(
                  label: 'Nama Warga', value: detail.displayName),
              DetailSectionWidget(label: 'Alamat Email', value: detail.email),
              DetailSectionWidget(
                  label: 'Nomor Telepon', value: detail.telepon),

              // Section: Isi Pengaduan
              const SectionHeaderWidget(title: 'Isi Pengaduan'),
              DetailSectionWidget(
                  label: 'Deskripsi', value: detail.keluhan, isContent: true),

              // Section: Lokasi Kejadian
              const SectionHeaderWidget(title: 'Lokasi Kejadian'),
              if (detail.koordinat.isNotEmpty) ...[
                MapWidget(detail: detail),
              ],
              DetailSectionWidget(
                  label: 'Alamat Lengkap',
                  value:
                      '${detail.alamat}\n${detail.kelurahan}, ${detail.kecamatan}',
                  isContent: true),
              DetailSectionWidget(label: 'Kecamatan ', value: detail.kecamatan),
              DetailSectionWidget(label: 'Kelurahan ', value: detail.kelurahan),

              if (detail.foto.isNotEmpty) ...[
                const SizedBox(height: 12),
                const SectionHeaderWidget(title: 'Lampiran'),
                const SizedBox(height: 10),
                ImageUtils.buildZoomableImage(
                  imageUrl: detail.foto,
                  onTap: () =>
                      ImageUtils.showImageFullscreen(context, detail.foto),
                ),
                const SizedBox(height: 20),
              ],

              const SizedBox(height: 12),

              // Action buttons
              ActionButtonsWidget(
                keluhan: keluhan,
                keluhanProvider: keluhanProvider,
                onDelete: () =>
                    _showDeleteConfirmation(keluhan, keluhanProvider),
                onComplete: () =>
                    _showCompleteConfirmation(keluhan, keluhanProvider),
              ),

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
                  Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      // Check if user can access chat using new permission logic
                      final canAccessChat = authProvider.canAccessChat(
                          keluhan.userId, keluhan.instansiId);

                      if (!canAccessChat) {
                        // Show disabled chat message for users without chat permission with refresh button
                        return Container(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade100,
                                    borderRadius: BorderRadius.circular(8),
                                    border:
                                        Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.info_outline,
                                          color: Colors.grey.shade600),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Anda hanya dapat melihat percakapan, tidak dapat mengirim pesan.',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Tooltip(
                                message: 'Refresh',
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGrey
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border:
                                        Border.all(color: AppTheme.lightGrey),
                                  ),
                                  child: IconButton(
                                    onPressed: () =>
                                        _loadTanggapanChat(keluhan.id),
                                    icon: const Icon(
                                      Icons.refresh,
                                      size: 20,
                                      color: AppTheme.primaryRed,
                                    ),
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }

                      return Container(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () =>
                                    _showFloatingChatModal(keluhan),
                                icon: const Icon(Icons.chat_bubble_outline,
                                    size: 20),
                                label: const Text('Tulis Pesan'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryRed,
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size(0, 48),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Tooltip(
                              message: 'Refresh',
                              child: Container(
                                decoration: BoxDecoration(
                                  color:
                                      AppTheme.lightGrey.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: AppTheme.lightGrey),
                                ),
                                child: IconButton(
                                  onPressed: () =>
                                      _loadTanggapanChat(keluhan.id),
                                  icon: const Icon(
                                    Icons.refresh,
                                    size: 20,
                                    color: AppTheme.primaryRed,
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 48,
                                    minHeight: 48,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
                                  child: Consumer<KeluhanProvider>(
                                    builder: (context, keluhanProvider, child) {
                                      return ChatBubbleWidget(
                                        tanggapan: tanggapan,
                                        isFromOPD: isFromOPD,
                                        originalUserName: keluhanProvider
                                            .keluhanDetail?.displayName,
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(width: 60),
                              ] else ...[
                                // Chat from user (right side)
                                const SizedBox(width: 60),
                                Expanded(
                                  child: Consumer<KeluhanProvider>(
                                    builder: (context, keluhanProvider, child) {
                                      return ChatBubbleWidget(
                                        tanggapan: tanggapan,
                                        isFromOPD: isFromOPD,
                                        originalUserName: keluhanProvider
                                            .keluhanDetail?.displayName,
                                      );
                                    },
                                  ),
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
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  // Check if user can access chat using new permission logic
                  final canAccessChat = authProvider.canAccessChat(
                      keluhan.userId, keluhan.instansiId);

                  if (!canAccessChat) {
                    // Show disabled chat message for users without chat permission with refresh button
                    return Container(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.info_outline,
                                      color: Colors.grey.shade600),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      'Anda hanya dapat melihat percakapan, tidak dapat mengirim pesan.',
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Tooltip(
                            message: 'Refresh',
                            child: Container(
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.lightGrey.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.lightGrey),
                              ),
                              child: IconButton(
                                onPressed: () => _loadTanggapanChat(keluhan.id),
                                icon: const Icon(
                                  Icons.refresh,
                                  size: 20,
                                  color: AppTheme.primaryRed,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return Container(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () => _showFloatingChatModal(keluhan),
                            icon:
                                const Icon(Icons.chat_bubble_outline, size: 20),
                            label: const Text('Tulis Pesan'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryRed,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(0, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Tooltip(
                          message: 'Refresh',
                          child: Container(
                            decoration: BoxDecoration(
                              color: AppTheme.lightGrey.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.lightGrey),
                            ),
                            child: IconButton(
                              onPressed: () => _loadTanggapanChat(keluhan.id),
                              icon: const Icon(
                                Icons.refresh,
                                size: 20,
                                color: AppTheme.primaryRed,
                              ),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'ditunda':
        return const Color(0xFFFF8C00);
      case 'diproses':
        return Colors.blue;
      case 'selesai':
        return const Color(0xFF28A745);
      case 'ditolak':
        return const Color(0xFFDC3545);
      default:
        return const Color(0xFF6C757D); // Default grey color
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

  // Show floating chat modal
  void _showFloatingChatModal(KeluhanModel keluhan) {
    bool messageSent = false; // Flag to track if message was sent

    showDialog(
      context: context,
      builder: (context) => FloatingChatModal(
        messageController: _messageController,
        selectedImage: _selectedImage,
        keluhanName: keluhan.name,
        onSendMessage: () {
          final keluhanProvider =
              Provider.of<KeluhanProvider>(context, listen: false);
          messageSent = true; // Mark that send was attempted
          _sendMessage(keluhan, keluhanProvider);
        },
        onImageSelected: (image) {
          setState(() {
            _selectedImage = image;
          });
          // Force rebuild of modal with new image
          if (image != null) {
            debugPrint('✅ Image selected for chat: ${image.path}');
          } else {
            debugPrint('❌ Image removed from chat');
          }
        },
      ),
    ).then((_) {
      // Clear message and image if modal was closed without sending
      if (!messageSent) {
        _messageController.clear();
        setState(() {
          _selectedImage = null;
        });
        debugPrint('Modal closed without sending. Message and image cleared.');
      }
    });
  }

  // Stop auto-refresh timer
  void _stopChatAutoRefresh() {
    _isInTanggapanTab = false;
    _chatRefreshTimer?.cancel();
    _chatRefreshTimer = null;
    debugPrint('Stopped chat auto-refresh');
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

      // Get notification provider
      final notificationProvider =
          Provider.of<NotificationProvider>(context, listen: false);

      // Get OPD name from keluhan detail if available
      String opdName = 'OPD Surabaya';
      if (keluhanProvider.keluhanDetail?.instansi.isNotEmpty == true) {
        opdName = keluhanProvider.keluhanDetail!.instansi;
      }

      final success = await keluhanProvider.sendBalasChat(
        tokenMedcen: authProvider.tokenMedcen!,
        tanggapan: message,
        keluhanId: keluhan.id,
        fotoPath: _selectedImage?.path,
        accessToken: authProvider.token, // Token for wargaku API
        notificationProvider: notificationProvider,
        opdName: opdName, // Use instansi name from keluhan detail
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
                      'Nomor Tiket: ${keluhan.name}',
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
}
