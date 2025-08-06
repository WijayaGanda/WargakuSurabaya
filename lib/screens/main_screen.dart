import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pandabar/pandabar.dart';
import '../utils/app_theme.dart';
import '../providers/auth_provider.dart';
import '../services/connectivity_service.dart';
import '../utils/constants.dart';
import '../widgets/user_activity_detector.dart';
import 'layanan_screen.dart';
import 'agenda_screen.dart';
import 'pengaduan_screen.dart';
import 'riwayat_pengaduan_screen.dart';
import 'profil_screen.dart';
import 'login_screen.dart';

class MainScreen extends StatefulWidget {
  final String? initialPage;

  const MainScreen({super.key, this.initialPage});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  String currentPage = 'layanan'; // Default page
  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialPage != null) {
      currentPage = widget.initialPage!;
    }
    _listenToConnectivity();
    _initializeAuth();
  }

  void _initializeAuth() {
    // Initialize auth when MainScreen starts
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final authProvider = context.read<AuthProvider>();

      debugPrint('🔄 MainScreen: Initializing auth...');
      await authProvider.initializeAuth();

      debugPrint('🔄 MainScreen: Auth initialized');
      debugPrint('🔄 Auth Status: ${authProvider.isLoggedIn}');
      debugPrint('🔄 User: ${authProvider.user?.username}');
      debugPrint('🔄 Has Token: ${authProvider.token != null}');

      // Set default page based on user role, hanya jika tidak ada initialPage yang di-set
      debugPrint('🔄 widget.initialPage: ${widget.initialPage}');
      debugPrint('🔄 currentPage before: $currentPage');

      if (widget.initialPage == null) {
        if (authProvider.isLoggedIn && authProvider.isAdmin()) {
          // OPD user - default to profil
          debugPrint('🔄 Setting currentPage to profil for OPD');
          setState(() {
            currentPage = 'profil';
          });
        } else {
          // Regular user or not logged in - default to layanan
          debugPrint('🔄 Setting currentPage to layanan for regular user');
          setState(() {
            currentPage = 'layanan';
          });
        }
      } else {
        debugPrint('🔄 Using initialPage: ${widget.initialPage}');
      }

      debugPrint('🔄 currentPage after: $currentPage');

      _checkAuthStatus();
    });
  }

  void _checkAuthStatus() {
    // Check auth status when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      debugPrint(
          '🔍 MainScreen initialized - Auth Status: ${authProvider.isLoggedIn}');
      debugPrint(
          '🔍 MainScreen initialized - User: ${authProvider.user?.username}');
      debugPrint(
          '🔍 MainScreen initialized - Has Token: ${authProvider.token != null}');
    });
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
    final authProvider = context.read<AuthProvider>();
    final String page = pageId.toString();

    debugPrint('🔍 Page changed to: $page');
    debugPrint('🔍 Auth Status: ${authProvider.isLoggedIn}');
    debugPrint('🔍 User: ${authProvider.user?.username}');
    debugPrint(
        '🔍 Token: ${authProvider.token != null ? 'Present' : 'Missing'}');

    // Ignore empty/placeholder tabs
    if (page.isEmpty) {
      debugPrint('🔍 Ignoring empty tab');
      return;
    }

    // Jika user belum login dan mencoba akses pengaduan/profil (seharusnya tidak bisa karena tab tidak muncul)
    // Tapi tetap kita handle untuk safety
    if ((page == 'pengaduan' ||
            page == 'riwayat_pengaduan' ||
            page == 'profil') &&
        !authProvider.isLoggedIn) {
      debugPrint('🔍 Redirecting to login because user not logged in');
      _navigateToLogin();
      return;
    }

    setState(() {
      currentPage = page;
    });
  }

  void _navigateToLogin() {
    if (!mounted) return;

    Navigator.of(context).push(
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
      builder: (context) => SafeArea(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Panggil 112',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Apakah Anda yakin ingin menghubungi nomor darurat 112?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.grey,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: const BorderSide(color: AppTheme.primaryRed),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          color: AppTheme.primaryRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        launchUrl(
                          Uri.parse('tel:112'),
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppTheme.primaryRed,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Panggil Sekarang',
                        style: TextStyle(
                          color: AppTheme.white,
                          fontWeight: FontWeight.w600,
                        ),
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

  // Helper methods untuk bottom navigation
  List<PandaBarButtonData> _getPandaBarItems(AuthProvider authProvider) {
    if (!authProvider.isLoggedIn) {
      // Belum login: Layanan, FAB, Agenda
      return [
        PandaBarButtonData(
          id: 'layanan',
          icon: Icons.apps_rounded,
          title: 'Layanan',
        ),
        PandaBarButtonData(
          id: '',
          icon: Icons.circle_sharp,
          title: '',
        ),
        PandaBarButtonData(
          id: '',
          icon: Icons.circle_sharp,
          title: '',
        ),
        PandaBarButtonData(
          id: 'agenda',
          icon: Icons.event_note_rounded,
          title: 'Agenda',
        ),
      ];
    } else if (authProvider.isAdmin()) {
      // OPD user: Pengaduan, FAB, Profil
      return [
        PandaBarButtonData(
          id: 'pengaduan',
          icon: Icons.report_problem_rounded,
          title: 'Pengaduan',
        ),
        PandaBarButtonData(
          id: '',
          icon: Icons.circle_sharp,
          title: '',
        ),
        PandaBarButtonData(
          id: '',
          icon: Icons.circle_sharp,
          title: '',
        ),
        PandaBarButtonData(
          id: 'profil',
          icon: Icons.person_rounded,
          title: 'Profil',
        ),
      ];
    } else {
      // User biasa: Layanan, Pengaduan, FAB, Agenda, Profil
      return [
        PandaBarButtonData(
          id: 'layanan',
          icon: Icons.apps_rounded,
          title: 'Layanan',
        ),
        PandaBarButtonData(
          id: 'pengaduan',
          icon: Icons.report_problem_rounded,
          title: 'Pengaduan',
        ),
        PandaBarButtonData(
          id: 'agenda',
          icon: Icons.event_note_rounded,
          title: 'Agenda',
        ),
        PandaBarButtonData(
          id: 'profil',
          icon: Icons.person_rounded,
          title: 'Profil',
        ),
      ];
    }
  }

  void _onPandaBarTap(String id) {
    _onPageChanged(id);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Jika user logout dan sedang di halaman yang memerlukan login, pindah ke layanan
        if (!authProvider.isLoggedIn &&
            (currentPage == 'pengaduan' ||
                currentPage == 'riwayat_pengaduan' ||
                currentPage == 'profil')) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                currentPage = 'layanan';
              });
            }
          });
        }

        return UserActivityDetector(
            child: PopScope(
          canPop: !(authProvider.isLoggedIn &&
              authProvider.isAdmin() &&
              currentPage == 'riwayat_pengaduan'),
          onPopInvokedWithResult: (didPop, result) {
            // Custom back behavior hanya untuk OPD user di halaman riwayat pengaduan
            if (!didPop &&
                authProvider.isLoggedIn &&
                authProvider.isAdmin() &&
                currentPage == 'riwayat_pengaduan') {
              setState(() {
                currentPage = 'profil';
              });
            }
          },
          child: Scaffold(
            extendBody: true, // Penting untuk FAB di tengah
            bottomNavigationBar: SafeArea(
              child: Container(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 15,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: PandaBar(
                  buttonData: _getPandaBarItems(authProvider),
                  onChange: (id) => _onPandaBarTap(id),
                  buttonSelectedColor: AppTheme.primaryRed,
                  backgroundColor: Colors.white,
                  buttonColor: AppTheme.grey,
                  fabColors: const [AppTheme.primaryRed, AppTheme.primaryPink],
                  fabIcon: const Icon(
                    Icons.phone,
                    color: Colors.white,
                    size: 28,
                  ),
                  onFabButtonPressed: _onFabPressed,
                ),
              ),
            ),
            body: Stack(
              children: [
                // Main content
                Builder(
                  builder: (context) {
                    switch (currentPage) {
                      case 'layanan':
                        return const LayananScreen();
                      case 'agenda':
                        return const AgendaScreen();
                      case 'pengaduan':
                        return const PengaduanScreen();
                      case 'riwayat_pengaduan':
                        return const RiwayatPengaduanScreen();
                      case 'profil':
                        return const ProfilScreen();
                      default:
                        // Default screen berdasarkan role user
                        if (authProvider.isLoggedIn) {
                          if (authProvider.isAdmin()) {
                            // Jika OPD, default ke Profil
                            return const ProfilScreen();
                          } else {
                            // Jika user biasa, default ke Layanan
                            return const LayananScreen();
                          }
                        } else {
                          // Jika belum login, default ke Layanan
                          return const LayananScreen();
                        }
                    }
                  },
                ),
                // Connectivity indicator
                if (!_isConnected)
                  Positioned(
                    left: 16,
                    bottom: 100,
                    child: FloatingActionButton.small(
                      onPressed: () => ConnectivityService().checkConnection(),
                      backgroundColor: Colors.red,
                      child: const Icon(Icons.wifi_off, color: Colors.white),
                    ),
                  ),
              ],
            ),
          ),
        ));
      },
    );
  }
}
