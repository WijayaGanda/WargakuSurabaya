import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:pandabar/pandabar.dart';
import '../../utils/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../providers/admin_auth_provider.dart';
import '../../services/connectivity_service.dart';
import '../../utils/constants.dart';
import '../../screens/login_screen.dart';

class AdminNavigationWrapper extends StatefulWidget {
  final String initialPage;
  final String currentPage;
  final Widget child;
  final Function(String) onPageChanged;

  const AdminNavigationWrapper({
    super.key,
    required this.initialPage,
    required this.currentPage,
    required this.child,
    required this.onPageChanged,
  });

  @override
  State<AdminNavigationWrapper> createState() => _AdminNavigationWrapperState();
}

class _AdminNavigationWrapperState extends State<AdminNavigationWrapper> {
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _listenToConnectivity();
  }

  void _listenToConnectivity() {
    ConnectivityService().connectionStatus.listen((isConnected) {
      if (mounted) {
        setState(() {
          _isConnected = isConnected;
        });

        if (!isConnected) {
          _showNoInternetDialog();
        }
      }
    });
  }

  void _showNoInternetDialog() {
    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.wifi_off, color: AppTheme.primaryRed),
            SizedBox(width: 10),
            Text('Tidak Ada Koneksi'),
          ],
        ),
        content: const Text(AppConstants.noInternetMessage),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ConnectivityService().checkConnection();
            },
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  void _onPageChanged(dynamic pageId) {
    // Ignore dummy buttons
    if (pageId == 'dummy1' || pageId == 'dummy2') {
      return;
    }

    final adminAuthProvider = context.read<AdminAuthProvider>();
    final authProvider = context.read<AuthProvider>();
    final String page = pageId.toString();

    // Cek apakah admin masih login (dummy admin atau OPD user)
    final bool isAdminLoggedIn = adminAuthProvider.isLoggedIn ||
        (authProvider.isLoggedIn && authProvider.isAdmin());

    if (!isAdminLoggedIn) {
      _navigateToLogin();
      return;
    }

    widget.onPageChanged(page);
  }

  void _navigateToLogin() {
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );
  }

  void _onFabPressed() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.admin_panel_settings,
              size: 48,
              color: AppTheme.primaryRed,
            ),
            const SizedBox(height: 16),
            const Text(
              'Panel Admin',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Anda sedang menggunakan panel admin untuk mengelola sistem Wargaku.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppTheme.grey,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  backgroundColor: AppTheme.primaryRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Tutup',
                  style: TextStyle(
                    color: AppTheme.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminAuthProvider>(
      builder: (context, adminAuthProvider, child) {
        return Scaffold(
          extendBody: true,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: PandaBar(
              buttonData: [
                PandaBarButtonData(
                  id: 'dashboard',
                  icon: Icons.home_rounded,
                  title: 'Beranda',
                ),
                PandaBarButtonData(
                  id: 'dummy1',
                  icon: Icons.brightness_1,
                  title: '',
                ),
                PandaBarButtonData(
                  id: 'dummy2',
                  icon: Icons.brightness_1,
                  title: '',
                ),
                PandaBarButtonData(
                  id: 'profil',
                  icon: Icons.person_rounded,
                  title: 'Profil',
                ),
              ],
              onChange: (dynamic id) => _onPageChanged(id),
              onFabButtonPressed: _onFabPressed,
              fabIcon:
                  const Icon(Icons.admin_panel_settings, color: Colors.white),
              fabColors: const [AppTheme.primaryRed, AppTheme.primaryPink],
              backgroundColor: AppTheme.white,
              buttonSelectedColor: AppTheme.primaryRed,
              buttonColor: AppTheme.grey,
            ),
          ),
          body: Material(
            child: widget.child,
          ),
          floatingActionButton: !_isConnected
              ? Container(
                  margin: const EdgeInsets.only(bottom: 100),
                  child: FloatingActionButton.small(
                    onPressed: () => ConnectivityService().checkConnection(),
                    backgroundColor: Colors.red,
                    child: const Icon(Icons.wifi_off, color: Colors.white),
                  ),
                )
              : null,
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
        );
      },
    );
  }
}
