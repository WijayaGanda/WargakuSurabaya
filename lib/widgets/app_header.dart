import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../screens/bookmarked_layanan_screen.dart';
import '../services/bookmark_service.dart';

class AppHeader extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData? leadingIcon;
  final VoidCallback? onLeadingPressed;
  final bool showBookmark;

  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.leadingIcon,
    this.onLeadingPressed,
    this.showBookmark = true,
  });

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  final BookmarkService _bookmarkService = BookmarkService.instance;
  Set<int> _bookmarkedIds = <int>{};

  @override
  void initState() {
    super.initState();
    if (widget.showBookmark) {
      _loadBookmarks();
    }
  }

  Future<void> _loadBookmarks() async {
    _bookmarkedIds = await _bookmarkService.getBookmarkedLayanan();
    if (mounted) {
      setState(() {});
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
      if (widget.showBookmark) {
        _loadBookmarks();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (widget.leadingIcon != null) ...[
                Container(
                  decoration: BoxDecoration(
                    color: AppTheme.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    onPressed: widget.onLeadingPressed,
                    icon: Icon(
                      widget.leadingIcon,
                      color: AppTheme.white,
                      size: 24,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.title,
                      style: const TextStyle(
                        color: AppTheme.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.subtitle,
                      style: const TextStyle(
                        color: AppTheme.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  // Bookmark Button
                  if (widget.showBookmark) ...[
                    Container(
                      decoration: BoxDecoration(
                        color: AppTheme.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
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
                    const SizedBox(width: 8),
                  ],
                  // Apps Icon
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
        ],
      ),
    );
  }
}
