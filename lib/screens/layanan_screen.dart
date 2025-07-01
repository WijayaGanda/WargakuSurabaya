import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../providers/layanan_provider.dart';
import '../models/kategori_model.dart';
import '../models/application_model.dart';
import '../services/bookmark_service.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import '../widgets/empty_widget.dart';
import 'webview_screen.dart';
import 'bookmarked_layanan_screen.dart';

class LayananScreen extends StatefulWidget {
  const LayananScreen({super.key});

  @override
  State<LayananScreen> createState() => _LayananScreenState();
}

class _LayananScreenState extends State<LayananScreen> {
  String _searchQuery = '';
  int? _selectedCategoryId;
  final TextEditingController _searchController = TextEditingController();
  final BookmarkService _bookmarkService = BookmarkService.instance;
  Set<int> _bookmarkedIds = <int>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
      _loadBookmarks();
    });
  }

  Future<void> _loadData() async {
    final layananProvider = context.read<LayananProvider>();
    await layananProvider.fetchKategoriApplications();
    await layananProvider.fetchApplications();
  }

  Future<void> _loadBookmarks() async {
    _bookmarkedIds = await _bookmarkService.getBookmarkedLayanan();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _toggleBookmark(ApplicationModel app) async {
    final success = await _bookmarkService.toggleBookmark(app.id);
    if (success) {
      await _loadBookmarks();
      if (mounted) {
        final isBookmarked = _bookmarkedIds.contains(app.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isBookmarked
                  ? '${app.nama} ditambahkan ke bookmark'
                  : '${app.nama} dihapus dari bookmark',
            ),
            backgroundColor: isBookmarked ? Colors.green : Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _navigateToBookmarks() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => const BookmarkedLayananScreen(),
      ),
    )
        .then((_) {
      // Refresh bookmarks when returning from bookmark screen
      _loadBookmarks();
    });
  }

  Future<void> _onRefresh() async {
    await _loadData();
    await _loadBookmarks();
  }

  String _getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return '';
    }
    // Jika sudah URL lengkap, return as is
    if (imagePath.startsWith('http')) {
      return imagePath;
    }
    // Jika hanya path, tambahkan base URL
    return '${AppConstants.imageBaseUrl}/$imagePath';
  }

  void _openApplication(ApplicationModel app) async {
    final url = app.homeUrl;
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('URL untuk ${app.nama} belum tersedia'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Uri uri;
    try {
      uri = Uri.parse(url);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('URL tidak valid: $url'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      // Cek apakah ini URL Play Store
      if (url.contains('play.google.com') ||
          uri.scheme == 'market' ||
          uri.scheme == 'intent') {
        // Buka di Play Store
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          throw Exception('Tidak dapat membuka Play Store');
        }
      }
      // Cek apakah ini URL web
      else if (uri.scheme == 'http' || uri.scheme == 'https') {
        // Buka di WebView
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => WebViewScreen(
              url: url,
              title: app.nama,
            ),
          ),
        );
      }
      // URL lainnya coba buka eksternal
      else {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          throw Exception('Tidak dapat membuka URL');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tidak dapat membuka ${app.nama}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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
              // Header
              _buildHeader(),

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
                      // Search Bar
                      _buildSearchBar(),

                      // Content Area
                      Expanded(
                        child: Consumer<LayananProvider>(
                          builder: (context, provider, child) {
                            if (provider.isLoading) {
                              return const LoadingWidget(
                                message: 'Memuat layanan...',
                              );
                            }

                            if (provider.errorMessage != null) {
                              return CustomErrorWidget(
                                message: provider.errorMessage!,
                                onRetry: _loadData,
                              );
                            }

                            final kategoriList = provider.kategoriList;
                            final applicationsList = provider.applicationsList;

                            if (kategoriList.isEmpty &&
                                applicationsList.isEmpty) {
                              return const EmptyWidget(
                                message: 'Belum ada layanan tersedia',
                                icon: Icons.apps_outlined,
                              );
                            }

                            return RefreshIndicator(
                              onRefresh: _onRefresh,
                              child:
                                  _buildContent(kategoriList, applicationsList),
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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Layanan Digital',
                      style: TextStyle(
                        color: AppTheme.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Pemerintah Kota Surabaya',
                      style: TextStyle(
                        color: AppTheme.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.white.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.apps_rounded,
                  color: AppTheme.white,
                  size: 24,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                  // Reset kategori yang dipilih ketika melakukan pencarian
                  if (_searchQuery.isNotEmpty) {
                    _selectedCategoryId = null;
                  }
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari layanan...',
                hintStyle: const TextStyle(color: AppTheme.grey),
                prefixIcon: const Icon(Icons.search, color: AppTheme.grey),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: AppTheme.grey),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                            _selectedCategoryId = null;
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppTheme.lightGrey,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryRed.withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: IconButton(
              onPressed: _navigateToBookmarks,
              icon: Stack(
                children: [
                  const Icon(
                    Icons.bookmark_outline,
                    color: AppTheme.white,
                    size: 24,
                  ),
                  if (_bookmarkedIds.isNotEmpty)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 12,
                          minHeight: 12,
                        ),
                        child: Text(
                          _bookmarkedIds.length > 9
                              ? '9+'
                              : _bookmarkedIds.length.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 8,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              tooltip: 'Layanan Tersimpan',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(List<KategoriModel> kategoriList,
      List<ApplicationModel> applicationsList) {
    // Filter berdasarkan kategori yang dipilih atau search query
    List<ApplicationModel> filteredApps = applicationsList.where((app) {
      // Jika ada kategori yang dipilih, filter berdasarkan kategori
      if (_selectedCategoryId != null) {
        return app.kategoriId == _selectedCategoryId;
      }

      // Jika tidak ada kategori dipilih, filter berdasarkan search query
      return _searchQuery.isEmpty ||
          app.nama.toLowerCase().contains(_searchQuery) ||
          app.deskripsi?.toLowerCase().contains(_searchQuery) == true;
    }).toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Kategori Layanan horizontal scroll
          if (kategoriList.isNotEmpty) ...[
            const Text(
              'Kategori Layanan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  // Chip "Semua Layanan"
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      selected: _selectedCategoryId == null,
                      onSelected: (bool selected) {
                        if (selected) {
                          setState(() {
                            _selectedCategoryId = null;
                            _searchQuery = '';
                            _searchController.clear();
                          });
                        }
                      },
                      backgroundColor: _selectedCategoryId == null
                          ? AppTheme.primaryRed
                              .withValues(alpha: 26) // 0.1 * 255 ≈ 26
                          : AppTheme.white,
                      selectedColor: AppTheme.primaryRed.withValues(alpha: 26),
                      label: const Text('Semua Layanan'),
                      labelStyle: TextStyle(
                        color: _selectedCategoryId == null
                            ? AppTheme.primaryRed
                            : AppTheme.darkGrey,
                        fontWeight: _selectedCategoryId == null
                            ? FontWeight.w600
                            : FontWeight.normal,
                      ),
                      side: BorderSide(
                        color: _selectedCategoryId == null
                            ? AppTheme.primaryRed
                            : AppTheme.lightGrey,
                      ),
                    ),
                  ),
                  // Kategori Chips
                  ...kategoriList.map((kategori) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        selected: _selectedCategoryId == kategori.id,
                        onSelected: (bool selected) {
                          setState(() {
                            _selectedCategoryId = selected ? kategori.id : null;
                            _searchQuery = '';
                            _searchController.clear();
                          });
                        },
                        backgroundColor: _selectedCategoryId == kategori.id
                            ? AppTheme.primaryRed.withValues(alpha: 26)
                            : AppTheme.white,
                        selectedColor:
                            AppTheme.primaryRed.withValues(alpha: 26),
                        label: Text(kategori.nama),
                        labelStyle: TextStyle(
                          color: _selectedCategoryId == kategori.id
                              ? AppTheme.primaryRed
                              : AppTheme.darkGrey,
                          fontWeight: _selectedCategoryId == kategori.id
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                        side: BorderSide(
                          color: _selectedCategoryId == kategori.id
                              ? AppTheme.primaryRed
                              : AppTheme.lightGrey,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],

          // Quick Access Apps (Featured)
          if (applicationsList.isNotEmpty) ...[
            const Text(
              'Akses Cepat',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 16),
            _buildQuickAccessGrid(applicationsList.take(4).toList()),
            const SizedBox(height: 30),
          ],

          // Applications List
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Semua Layanan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
              ),
              Text(
                '${filteredApps.length} layanan',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (filteredApps.isEmpty && _searchQuery.isNotEmpty)
            const EmptyWidget(
              message: 'Tidak ada layanan yang ditemukan',
              icon: Icons.search_off,
            )
          else
            _buildApplicationsList(filteredApps),

          const SizedBox(height: 100), // Space for bottom navigation
        ],
      ),
    );
  }

  Widget _buildQuickAccessGrid(List<ApplicationModel> apps) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.9,
      ),
      itemCount: apps.length,
      itemBuilder: (context, index) {
        final app = apps[index];
        return _buildQuickAccessCard(app);
      },
    );
  }

  Widget _buildQuickAccessCard(ApplicationModel app) {
    final imageUrl = _getImageUrl(app.iconUrl);
    final isBookmarked = _bookmarkedIds.contains(app.id);

    return Container(
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryRed.withValues(alpha: 0.2),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          InkWell(
            onTap: () => _openApplication(app),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Icon dengan fallback
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: imageUrl.isNotEmpty
                          ? Image.network(
                              imageUrl,
                              width: 32,
                              height: 32,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return const Icon(
                                  Icons.app_registration,
                                  color: AppTheme.white,
                                  size: 20,
                                );
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                if (loadingProgress == null) return child;
                                return const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppTheme.white),
                                  ),
                                );
                              },
                            )
                          : const Icon(
                              Icons.app_registration,
                              color: AppTheme.white,
                              size: 20,
                            ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    app.nama,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.white,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          // Bookmark button
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => _toggleBookmark(app),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppTheme.white.withValues(alpha: 0.9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                  color: isBookmarked ? AppTheme.primaryRed : AppTheme.grey,
                  size: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationsList(List<ApplicationModel> applications) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: applications.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final app = applications[index];
        return _buildApplicationCard(app);
      },
    );
  }

  Widget _buildApplicationCard(ApplicationModel app) {
    final imageUrl = _getImageUrl(app.iconUrl);
    final isBookmarked = _bookmarkedIds.contains(app.id);

    return InkWell(
      onTap: () => _openApplication(app),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: AppTheme.lightGrey,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Icon Container dengan gambar dari API
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: imageUrl.isEmpty ? AppTheme.primaryGradient : null,
                  color: imageUrl.isNotEmpty ? AppTheme.lightGrey : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: imageUrl.isNotEmpty
                      ? Image.network(
                          imageUrl,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                gradient: AppTheme.primaryGradient,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.app_registration,
                                color: AppTheme.white,
                                size: 24,
                              ),
                            );
                          },
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppTheme.lightGrey,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        AppTheme.primaryRed),
                                  ),
                                ),
                              ),
                            );
                          },
                        )
                      : const Icon(
                          Icons.app_registration,
                          color: AppTheme.white,
                          size: 24,
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.nama,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                    if (app.deskripsi != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        app.deskripsi!,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppTheme.grey,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: app.homeUrl != null &&
                                    app.homeUrl!
                                        .isNotEmpty // Ganti dari urlWebsite ke homeUrl
                                ? Colors.green.withValues(alpha: 0.1)
                                : Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            app.homeUrl != null && app.homeUrl!.isNotEmpty
                                ? 'Tersedia'
                                : 'Segera Hadir', // Ganti dari urlWebsite ke homeUrl
                            style: TextStyle(
                              fontSize: 12,
                              color: app.homeUrl != null &&
                                      app.homeUrl!.isNotEmpty
                                  ? Colors.green
                                  : Colors
                                      .orange, // Ganti dari urlWebsite ke homeUrl
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (app.namaKategori != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryRed.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              app.namaKategori!,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.primaryRed,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              // Bookmark button
              GestureDetector(
                onTap: () => _toggleBookmark(app),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  margin: const EdgeInsets.only(left: 4),
                  decoration: BoxDecoration(
                    color: isBookmarked
                        ? AppTheme.primaryRed.withValues(alpha: 0.1)
                        : AppTheme.lightGrey,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: isBookmarked ? AppTheme.primaryRed : AppTheme.grey,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              const Icon(
                Icons.arrow_forward_ios,
                color: AppTheme.grey,
                size: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
