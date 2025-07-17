import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'admin/providers/admin_auth_provider.dart'; // Tambahkan ini
import 'admin/providers/pengaduan_admin_provider.dart';
import 'admin/screens/admin_main_screen.dart';
import 'providers/agenda_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/keluhan_provider.dart';
import 'providers/layanan_provider.dart';
import 'providers/location_provider.dart';
import 'providers/pengaduan_provider.dart';
import 'providers/update_profile_provider.dart';
import 'providers/change_password_provider.dart';
import 'screens/main_screen.dart';
import 'screens/splash_screen.dart';
import 'services/connectivity_service.dart';
import 'services/storage_service.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id', null);

  runApp(const MyApp());
}

// Global navigation key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => LayananProvider()),
        ChangeNotifierProvider(create: (_) => AgendaProvider()),
        ChangeNotifierProvider(create: (_) => KeluhanProvider()),
        ChangeNotifierProvider(create: (_) => PengaduanProvider()),
        ChangeNotifierProvider(create: (_) => UpdateProfileProvider()),
        ChangeNotifierProvider(create: (_) => ChangePasswordProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => PengaduanAdminProvider()),
        ChangeNotifierProvider(
            create: (_) => AdminAuthProvider()), // Tambahkan ini
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        home: const SplashScreenWrapper(),
      ),
    );
  }
}

class SplashScreenWrapper extends StatefulWidget {
  const SplashScreenWrapper({super.key});

  @override
  State<SplashScreenWrapper> createState() => _SplashScreenWrapperState();
}

class _SplashScreenWrapperState extends State<SplashScreenWrapper> {
  @override
  void initState() {
    super.initState();
    _initializeAndNavigate();
  }

  Future<void> _initializeAndNavigate() async {
    // Wait for splash screen duration
    await Future.delayed(const Duration(seconds: 3));

    if (mounted) {
      debugPrint(
          '🚀 SplashScreenWrapper: Initializing auth before navigation...');

      final authProvider = context.read<AuthProvider>();
      final adminAuthProvider = context.read<AdminAuthProvider>();

      // Initialize auth providers
      await authProvider.initializeAuth();
      await adminAuthProvider.initializeAdminAuth();

      debugPrint('🚀 SplashScreenWrapper: Auth initialized');
      debugPrint('🚀 Auth Status: ${authProvider.isLoggedIn}');
      debugPrint('🚀 Admin Status: ${adminAuthProvider.isLoggedIn}');
      debugPrint('🚀 User: ${authProvider.user?.username}');
      debugPrint('🚀 Has Token: ${authProvider.token != null}');

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const MainScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const SplashScreen();
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    debugPrint('🚀 === STARTING APP INITIALIZATION ===');

    // Initialize connectivity service
    ConnectivityService().initialize();

    // Debug: Print stored data before initialization
    await StorageService.debugPrintAllStoredData();

    // Initialize auth provider and wait for completion
    if (mounted) {
      final authProvider = context.read<AuthProvider>();
      final adminAuthProvider = context.read<AdminAuthProvider>();

      await authProvider.initializeAuth();
      await adminAuthProvider.initializeAdminAuth();

      // Debug: Print auth status after initialization
      debugPrint('📊 === FINAL AUTH STATUS ===');
      debugPrint('Auth Status: ${authProvider.isLoggedIn}');
      debugPrint('Admin Status: ${adminAuthProvider.isLoggedIn}');
      debugPrint('Has Token: ${authProvider.token != null}');
      debugPrint('Has User: ${authProvider.user != null}');
      debugPrint('User Role: ${authProvider.user?.role}');
      debugPrint('User isAdmin: ${authProvider.user?.isAdmin()}');
      debugPrint('User isUser: ${authProvider.user?.isUser()}');
      debugPrint('Admin User: ${adminAuthProvider.adminUser?.nama}');
      debugPrint('Token: ${authProvider.token}');
      debugPrint('==========================');
    }

    // Small delay for smooth transition and ensure navigation is safe
    if (mounted) {
      await Future.delayed(const Duration(milliseconds: 500));
      debugPrint('⏰ Initialization delay completed, performing navigation...');

      if (mounted) {
        _performNavigation();
      }
    }
  }

  void _performNavigation() {
    if (_hasNavigated) {
      debugPrint('⚠️ Navigation already performed, skipping...');
      return;
    }

    final authProvider = context.read<AuthProvider>();
    final adminAuthProvider = context.read<AdminAuthProvider>();

    debugPrint('🔀 === NAVIGATION DECISION ===');
    debugPrint('Admin logged in: ${adminAuthProvider.isLoggedIn}');
    debugPrint('User logged in: ${authProvider.isLoggedIn}');
    debugPrint('User is admin: ${authProvider.isAdmin()}');
    debugPrint('============================');

    _hasNavigated = true;

    // Pastikan hanya satu navigation yang terjadi
    if (adminAuthProvider.isLoggedIn) {
      // Dummy admin navigation
      debugPrint('🏃 Navigating to Admin (dummy)');
      _navigateToAdminScreen();
    } else if (authProvider.isLoggedIn && authProvider.isAdmin()) {
      // OPD user navigation
      debugPrint('🏃 Navigating to Admin (OPD)');
      _navigateToAdminScreen();
    } else if (authProvider.isLoggedIn && authProvider.isUser()) {
      // Regular user yang sudah login - langsung ke MainScreen
      debugPrint('🏃 Navigating to MainScreen (logged in user)');
      _navigateToMainScreen();
    } else {
      // Not logged in - langsung ke MainScreen (yang berisi layanan)
      debugPrint('🏃 Navigating to MainScreen (not logged in)');
      _navigateToMainScreen();
    }
  }

  void _navigateToAdminScreen() {
    if (!mounted) return;

    debugPrint('🏃‍♂️ Executing navigation to AdminMainScreen...');
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const AdminMainScreen()),
    );
  }

  void _navigateToMainScreen() {
    if (!mounted) return;

    debugPrint('🏃‍♀️ Executing navigation to MainScreen...');
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
        ),
      ),
    );
  }
}
