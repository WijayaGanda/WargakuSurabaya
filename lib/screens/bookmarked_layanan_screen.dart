import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../providers/layanan_provider.dart';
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
  final BookmarkService _bookmarkService = BookmarkService.instance;
  Set<int> _bookmarkedIds = <int>{};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() => _isLoading = true);
    _bookmarkedIds = await _bookmarkService.getBookmarkedLayanan();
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
      if (url.contains('play.google.com') ||
          uri.scheme == 'market' ||
          uri.scheme == 'intent') {
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          throw Exception('Tidak dapat membuka Play Store');
        }
      } else if (uri.scheme == 'http' || uri.scheme == 'https') {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => WebViewScreen(
              url: url,
              title: app.nama,
            ),
          ),
        );
      } else {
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

  Future<void> _removeFromBookmark(ApplicationModel app) async {
    final success = await _bookmarkService.removeBookmark(app.id);
    if (success) {
      await _loadBookmarks();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${app.nama} dihapus dari bookmark'),
            backgroundColor: AppTheme.primaryRed,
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
    return Consumer<LayananProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const LoadingWidget(message: 'Memuat layanan...');
        }

        final bookmarkedApps = provider.applicationsList
            .where((app) => _bookmarkedIds.contains(app.id))
            .toList();

        if (bookmarkedApps.isEmpty) {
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
                    '${bookmarkedApps.length} layanan',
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
                  itemCount: bookmarkedApps.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final app = bookmarkedApps[index];
                    return _buildBookmarkedAppCard(app);
                  },
                ),
              ),
            ],
          ),
        );
      },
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
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color:
                                app.homeUrl != null && app.homeUrl!.isNotEmpty
                                    ? Colors.green.withValues(alpha: 0.1)
                                    : Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            app.homeUrl != null && app.homeUrl!.isNotEmpty
                                ? 'Tersedia'
                                : 'Segera Hadir',
                            style: TextStyle(
                              fontSize: 12,
                              color:
                                  app.homeUrl != null && app.homeUrl!.isNotEmpty
                                      ? Colors.green
                                      : Colors.orange,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        if (app.namaKategori != null) ...[
                          const SizedBox(width: 8),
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
                      ],
                    ),
                  ],
                ),
              ),

              // Actions
              Column(
                children: [
                  // Remove bookmark button
                  IconButton(
                    onPressed: () => _removeFromBookmark(app),
                    icon: const Icon(
                      Icons.bookmark,
                      color: AppTheme.primaryRed,
                      size: 24,
                    ),
                    tooltip: 'Hapus dari bookmark',
                  ),
                  // Open app button
                  IconButton(
                    onPressed: () => _openApplication(app),
                    icon: const Icon(
                      Icons.arrow_forward_ios,
                      color: AppTheme.grey,
                      size: 16,
                    ),
                    tooltip: 'Buka layanan',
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
