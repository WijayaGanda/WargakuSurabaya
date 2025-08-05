import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../screens/bookmarked_layanan_screen.dart';
import '../screens/login_screen.dart';
import '../providers/bookmark_provider.dart';
import '../providers/auth_provider.dart';

class AppHeader extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData? leadingIcon;
  final VoidCallback? onLeadingPressed;
  final bool showBookmark;
  final VoidCallback? onBookmarkChanged;
  final bool? isLoggedIn; // New parameter to check login status

  const AppHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.leadingIcon,
    this.onLeadingPressed,
    this.showBookmark = true,
    this.onBookmarkChanged,
    this.isLoggedIn,
  });

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader> {
  @override
  void initState() {
    super.initState();
  }

  void _navigateToBookmarks() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => const BookmarkedLayananScreen(),
      ),
    )
        .then((hasChanges) {
      // If bookmark was changed, trigger parent refresh
      if (hasChanges == true && widget.onBookmarkChanged != null) {
        widget.onBookmarkChanged!();
      }
    });
  }

  void _navigateToLogin() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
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
                  // Bookmark Button (jika sudah login dan bukan OPD) atau Login Button (jika belum login)
                  if (widget.showBookmark) ...[
                    widget.isLoggedIn == true
                        ? Consumer<AuthProvider>(
                            builder: (context, authProvider, child) {
                              // Jika user adalah OPD/admin, jangan tampilkan bookmark
                              if (authProvider.isAdmin()) {
                                return const SizedBox.shrink();
                              }

                              return Container(
                                decoration: BoxDecoration(
                                  color: AppTheme.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: IconButton(
                                  onPressed: _navigateToBookmarks,
                                  icon: Consumer<BookmarkProvider>(
                                    builder:
                                        (context, bookmarkProvider, child) {
                                      return Stack(
                                        children: [
                                          const Icon(
                                            Icons.bookmark_outline,
                                            color: AppTheme.white,
                                            size: 24,
                                          ),
                                          if (bookmarkProvider
                                              .bookmarkedIds.isNotEmpty)
                                            Positioned(
                                              right: 0,
                                              top: -3,
                                              child: Container(
                                                padding:
                                                    const EdgeInsets.all(2),
                                                decoration: const BoxDecoration(
                                                  color: Colors.green,
                                                  shape: BoxShape.circle,
                                                ),
                                                constraints:
                                                    const BoxConstraints(
                                                  minWidth: 12,
                                                  minHeight: 12,
                                                ),
                                                child: Text(
                                                  bookmarkProvider.bookmarkedIds
                                                              .length >
                                                          9
                                                      ? '9+'
                                                      : bookmarkProvider
                                                          .bookmarkedIds.length
                                                          .toString(),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                ),
                                              ),
                                            ),
                                        ],
                                      );
                                    },
                                  ),
                                  tooltip: 'Layanan Tersimpan',
                                ),
                              );
                            },
                          )
                        : GestureDetector(
                            onTap: _navigateToLogin,
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color:
                                        AppTheme.white.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: IconButton(
                                    onPressed: _navigateToLogin,
                                    icon: const Icon(
                                      Icons.login,
                                      color: AppTheme.white,
                                      size: 24,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Login',
                                  style: TextStyle(
                                    color: AppTheme.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
