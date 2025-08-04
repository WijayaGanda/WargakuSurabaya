import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../providers/layanan_provider.dart';
import '../providers/auth_provider.dart';
import '../models/application_model.dart';
import '../services/bookmark_service.dart';
import '../widgets/loading_widget.dart';
import '../widgets/empty_widget.dart';
import 'webview_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class BookmarkedLayananScreen extends StatefulWidget {
  const BookmarkedLayananScreen({super.key});

  @override
  State<BookmarkedLayananScreen> createState() =>
      _BookmarkedLayananScreenState();
}

class _BookmarkedLayananScreenState extends State<BookmarkedLayananScreen> {
  bool _isLoading = true;
  List<ApplicationModel> _bookmarkedApplications = [];
  final BookmarkService _bookmarkService = BookmarkService.instance;

  @override
  void initState() {
    super.initState();
    _loadBookmarkedLayanan();
  }

  Future<void> _loadBookmarkedLayanan() async {
    setState(() => _isLoading = true);

    final layananProvider =
        Provider.of<LayananProvider>(context, listen: false);
    final authProvider = Provider.of<AuthProvider>(context, listen: false);

    // Load applications with user token to get bookmark data
    await layananProvider.fetchAppList(accessToken: authProvider.token);

    // Filter applications that have bookmark data (not null)
    _bookmarkedApplications = layananProvider.applicationsList
        .where((app) => app.isBookmarked)
        .toList();

    setState(() => _isLoading = false);
  }

  String _getImageUrl(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) return '';
    if (imagePath.startsWith('http')) return imagePath;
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

    try {
      if (url.startsWith('http://') || url.startsWith('https://')) {
        // Navigate to WebView for HTTP/HTTPS URLs
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => WebViewScreen(
              title: app.nama,
              url: url,
            ),
          ),
        );
      } else {
        // Launch external app for other URL schemes
        final uri = Uri.parse(url);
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

  Future<void> _toggleBookmark(ApplicationModel app) async {
    // Get access token from AuthProvider
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final accessToken = authProvider.token;

    final success = await _bookmarkService.toggleBookmark(app.id, accessToken);
    if (success) {
      // Force refresh data layanan from API to sync bookmarks
      final layananProvider =
          Provider.of<LayananProvider>(context, listen: false);
      await layananProvider.fetchAppList(accessToken: accessToken);

      // Reload the bookmarked layanan list
      await _loadBookmarkedLayanan();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${app.nama} dihapus dari bookmark'),
            backgroundColor: Colors.orange,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal menghapus bookmark'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Layanan Tersimpan',
          style: TextStyle(
            color: AppTheme.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.primaryRed,
        iconTheme: const IconThemeData(color: AppTheme.white),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: Container(
          margin: const EdgeInsets.only(top: 20),
          decoration: const BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          child: _isLoading
              ? const LoadingWidget(message: 'Memuat layanan tersimpan...')
              : _buildContent(),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (_bookmarkedApplications.isEmpty) {
      return const EmptyWidget(
        message: 'Belum ada layanan yang disimpan',
        icon: Icons.bookmark_border,
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header info
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Layanan Tersimpan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
              ),
              Text(
                '${_bookmarkedApplications.length} layanan',
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.grey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Bookmarked Apps List
          Expanded(
            child: ListView.separated(
              itemCount: _bookmarkedApplications.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final app = _bookmarkedApplications[index];
                return _buildBookmarkedAppCard(app);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookmarkedAppCard(ApplicationModel app) {
    final imageUrl = _getImageUrl(app.iconUrl);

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
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon Container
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
                        )
                      : const Icon(
                          Icons.app_registration,
                          color: AppTheme.white,
                          size: 24,
                        ),
                ),
              ),
              const SizedBox(width: 16),

              // App Info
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
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (app.deskripsi != null && app.deskripsi!.isNotEmpty) ...[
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
                    // Bookmark info from API
                  ],
                ),
              ),

              // Action Buttons
              Column(
                children: [
                  // Bookmark button (clickable to unbookmark)
                  GestureDetector(
                    onTap: () => _toggleBookmark(app),
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      child: const Icon(
                        Icons.bookmark,
                        color: AppTheme.primaryRed,
                        size: 24,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Open app button
                  GestureDetector(
                    onTap: () => _openApplication(app),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryRed.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.open_in_new,
                        color: AppTheme.primaryRed,
                        size: 18,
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
}
