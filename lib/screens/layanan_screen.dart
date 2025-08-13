import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../providers/layanan_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/bookmark_provider.dart';
import '../models/kategori_model.dart';
import '../models/application_model.dart';
import '../widgets/loading_widget.dart';
import '../widgets/error_widget.dart';
import '../widgets/empty_widget.dart';
import '../widgets/app_header.dart';
import 'webview_screen.dart';

class LayananScreen extends StatefulWidget {
  const LayananScreen({super.key});

  @override
  State<LayananScreen> createState() => _LayananScreenState();
}

class _LayananScreenState extends State<LayananScreen> {
  String _searchQuery = '';
  int? _selectedCategoryId;
  final TextEditingController _searchController = TextEditingController();
  List<ApplicationModel> _recentApplications = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
      _loadRecentApplications();
    });
  }

  Future<void> _loadRecentApplications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recentData = prefs.getStringList('recent_applications') ?? [];

      setState(() {
        _recentApplications = recentData.map((jsonStr) {
          final jsonData = json.decode(jsonStr);
          return ApplicationModel.fromJson(jsonData);
        }).toList();
      });
    } catch (e) {
      // Jika error, set sebagai empty list
      setState(() {
        _recentApplications = [];
      });
    }
  }

  Future<void> _addToRecent(ApplicationModel app) async {
    setState(() {
      // Hapus app dari list jika sudah ada
      _recentApplications.removeWhere((item) => item.id == app.id);

      // Tambahkan di posisi pertama
      _recentApplications.insert(0, app);

      // Batasi maksimal 4 item
      if (_recentApplications.length > 4) {
        _recentApplications = _recentApplications.take(4).toList();
      }
    });

    // Simpan ke SharedPreferences
    await _saveRecentApplications();
  }

  Future<void> _saveRecentApplications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final recentData = _recentApplications.map((app) {
        return json.encode(app.toJson());
      }).toList();

      await prefs.setStringList('recent_applications', recentData);
    } catch (e) {
      // Handle error jika perlu
      debugPrint('Error saving recent applications: $e');
    }
  }

  Future<void> _loadData() async {
    final layananProvider = context.read<LayananProvider>();
    final authProvider = context.read<AuthProvider>();
    final bookmarkProvider = context.read<BookmarkProvider>();

    // Call API with or without access token based on login status
    String? accessToken;
    if (authProvider.isLoggedIn && authProvider.token != null) {
      accessToken = authProvider.token;
    }

    // Load layanan and bookmarks together
    await Future.wait([
      layananProvider.fetchAppList(accessToken: accessToken),
      bookmarkProvider.loadBookmarks(accessToken),
    ]);
  }

  Future<void> _toggleBookmark(ApplicationModel app) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final bookmarkProvider =
        Provider.of<BookmarkProvider>(context, listen: false);
    final accessToken = authProvider.token;

    final success = await bookmarkProvider.toggleBookmark(app.id, accessToken);
    if (success) {
      if (mounted) {
        final isBookmarked = bookmarkProvider.isBookmarked(app.id);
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
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengubah bookmark'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _onRefresh() async {
    await _loadData();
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
    // Debug debugPrint untuk monitoring
    debugPrint('=== DEBUG: Opening Application ===');
    debugPrint('App ID: ${app.id}');
    debugPrint('App Name: ${app.nama}');
    debugPrint('Auth URL: ${app.authUrl}');
    debugPrint('Home URL: ${app.homeUrl}');
    debugPrint('Visibility: ${app.visibility}');
    debugPrint('===================================');

    // Tambahkan ke recent applications
    _addToRecent(app);

    final authProvider = context.read<AuthProvider>();
    debugPrint('User logged in: ${authProvider.isLoggedIn}');

    // URL yang akan digunakan berdasarkan status login
    String? urlToUse;
    if (authProvider.isLoggedIn &&
        app.authUrlMobile != null &&
        app.authUrlMobile!.isNotEmpty) {
      // Jika user sudah login dan authUrl tersedia, gunakan authUrl dengan access token
      String baseAuthUrl = app.authUrlMobile!;
      String? accessToken = authProvider.token;

      if (accessToken != null && accessToken.isNotEmpty) {
        // Tambahkan access token sebagai parameter
        String separator = baseAuthUrl.contains('?') ? '&' : '?';
        urlToUse = '$baseAuthUrl${separator}access_token=$accessToken';

        debugPrint('=== Adding Access Token to Auth URL ===');
        debugPrint('Base Auth URL: $baseAuthUrl');
        debugPrint('Access Token: ${accessToken.substring(0, 10)}...');
        debugPrint('Final URL: $urlToUse');
        debugPrint('======================================');
      } else {
        urlToUse = baseAuthUrl;
        debugPrint('Using Auth URL without token: $urlToUse');
      }
    } else {
      // Jika user belum login atau authUrl tidak tersedia, gunakan homeUrl
      urlToUse = app.homeUrl;
    }

    if (urlToUse == null || urlToUse.isEmpty) {
      urlToUse = app.authUrl;
      return;
    }

    // Setelah validasi, kita tahu url tidak null
    final String url = urlToUse;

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
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  return AppHeader(
                    title: 'Layanan Digital',
                    subtitle: 'Pemerintah Kota Surabaya',
                    showBookmark: true,
                    isLoggedIn: authProvider.isLoggedIn,
                    onBookmarkChanged: () {
                      // Refresh handled automatically by Provider
                    },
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

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(20),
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
    );
  }

  Widget _buildContent(List<KategoriModel> kategoriList,
      List<ApplicationModel> applicationsList) {
    final authProvider = context.read<AuthProvider>();

    // Filter berdasarkan kategori yang dipilih atau search query dan visibility
    List<ApplicationModel> filteredApps = applicationsList.where((app) {
      // Filter berdasarkan visibility - jika belum login, hanya tampilkan public
      if (!authProvider.isLoggedIn && app.visibility != 'public') {
        return false;
      }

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
                  // Kategori Chips - filter kategori yang memiliki aplikasi sesuai dengan status login
                  ...kategoriList.where((kategori) {
                    // Jika belum login, hanya tampilkan kategori yang memiliki minimal 1 aplikasi public
                    if (!authProvider.isLoggedIn) {
                      return applicationsList.any((app) =>
                          app.kategoriId == kategori.id &&
                          app.visibility == 'public');
                    }
                    // Jika sudah login, tampilkan semua kategori yang memiliki aplikasi
                    return applicationsList
                        .any((app) => app.kategoriId == kategori.id);
                  }).map((kategori) {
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

          // Quick Access Apps (Recently Opened)
          if (_recentApplications.isNotEmpty) ...[
            const Text(
              'Layanan Terakhir Dibuka',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 16),
            _buildQuickAccessGrid(_recentApplications, authProvider.isLoggedIn),
            const SizedBox(height: 30),
          ] else ...[
            // Empty state for recent applications
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.shade200,
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.history,
                    size: 48,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Belum Ada Layanan yang Dibuka',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Layanan yang baru dibuka akan muncul di sini',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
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
            _buildApplicationsList(filteredApps, authProvider.isLoggedIn),

          const SizedBox(height: 100), // Space for bottom navigation
        ],
      ),
    );
  }

  Widget _buildQuickAccessGrid(List<ApplicationModel> apps, bool isLoggedIn) {
    return Container(
      padding: const EdgeInsets.only(top: 4),
      child: GridView.builder(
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
          return _buildQuickAccessCard(app, isLoggedIn);
        },
      ),
    );
  }

  Widget _buildQuickAccessCard(ApplicationModel app, bool isLoggedIn) {
    final imageUrl = _getImageUrl(app.iconUrl);

    return Consumer<BookmarkProvider>(
      builder: (context, bookmarkProvider, child) {
        final isBookmarked = bookmarkProvider.isBookmarked(app.id);

        return Container(
            margin: const EdgeInsets.only(top: 12, right: 12),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primaryRed.withValues(alpha: 0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: InkWell(
                    onTap: () => _openApplication(app),
                    borderRadius: BorderRadius.circular(24),
                    child: Padding(
                      padding: const EdgeInsets.all(
                          6), // Kurangi padding dari 8 ke 6
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize
                            .min, // Tambahkan ini untuk mengurangi space
                        children: [
                          // Icon dengan fallback
                          Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: imageUrl.isNotEmpty
                                  ? Image.network(
                                      imageUrl,
                                      width: 20,
                                      height: 20,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return const Icon(
                                          Icons.app_registration,
                                          color: AppTheme.white,
                                          size: 20,
                                        );
                                      },
                                      loadingBuilder:
                                          (context, child, loadingProgress) {
                                        if (loadingProgress == null) {
                                          return child;
                                        }
                                        return const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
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
                          const SizedBox(
                              height: 4), // Kurangi spacing dari 6 ke 4
                          Flexible(
                            child: Text(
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
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // Bookmark button positioned outside card - floating style sama seperti semua layanan
                // Hanya tampil jika user sudah login
                if (isLoggedIn)
                  Positioned(
                    top: -12,
                    right: -12,
                    child: GestureDetector(
                      onTap: () => _toggleBookmark(app),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isBookmarked
                              ? AppTheme.primaryRed
                              : Colors.grey.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(2, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                          color: AppTheme.white,
                          size: 16,
                        ),
                      ),
                    ),
                  ),
              ],
            ));
      },
    );
  }

  Widget _buildApplicationsList(
      List<ApplicationModel> applications, bool isLoggedIn) {
    return Container(
      padding: const EdgeInsets.only(top: 4),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: applications.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final app = applications[index];
          return _buildApplicationCard(app, isLoggedIn);
        },
      ),
    );
  }

  Widget _buildApplicationCard(ApplicationModel app, bool isLoggedIn) {
    final imageUrl = _getImageUrl(app.iconUrl);

    return Consumer<BookmarkProvider>(
      builder: (context, bookmarkProvider, child) {
        final isBookmarked = bookmarkProvider.isBookmarked(app.id);

        return Stack(clipBehavior: Clip.none, children: [
          Container(
            margin: EdgeInsets.only(
              top: 12,
              right: isLoggedIn ? 12 : 0, // Adjust margin if bookmark is hidden
            ),
            child: InkWell(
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
                          gradient: imageUrl.isEmpty
                              ? AppTheme.primaryGradient
                              : null,
                          color:
                              imageUrl.isNotEmpty ? AppTheme.lightGrey : null,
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
                                  loadingBuilder:
                                      (context, child, loadingProgress) {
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
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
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
                            // Hanya menampilkan kategori, hapus status tersedia
                            if (app.namaKategori != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryRed
                                      .withValues(alpha: 0.1),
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
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.arrow_forward_ios,
                        color: AppTheme.grey,
                        size: 14,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Bookmark button positioned outside card - floating style (hanya tampil jika sudah login)
          if (isLoggedIn)
            Positioned(
              top: -12,
              right: -12,
              child: GestureDetector(
                onTap: () => _toggleBookmark(app),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isBookmarked
                        ? AppTheme.primaryRed
                        : Colors.grey.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(2, 3),
                      ),
                    ],
                  ),
                  child: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: AppTheme.white,
                    size: 16,
                  ),
                ),
              ),
            ),
        ]);
      },
    );
  }
}
