import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:wargakuv3/providers/notification_provider.dart';
import 'package:wargakuv3/providers/fcm_provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'providers/agenda_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/bookmark_provider.dart';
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
  await Firebase.initializeApp();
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
        ChangeNotifierProvider(create: (_) => BookmarkProvider()),
        ChangeNotifierProvider(create: (_) => LayananProvider()),
        ChangeNotifierProvider(create: (_) => AgendaProvider()),
        ChangeNotifierProvider(create: (_) => KeluhanProvider()),
        ChangeNotifierProvider(create: (_) => PengaduanProvider()),
        ChangeNotifierProvider(create: (_) => UpdateProfileProvider()),
        ChangeNotifierProvider(create: (_) => ChangePasswordProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => FCMProvider()),
        ChangeNotifierProvider(create: (_) => LocationProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        navigatorKey: navigatorKey,
        initialRoute: '/splash',
        routes: {
          '/splash': (context) => const SplashScreenWrapper(),
          '/': (context) {
            final args = ModalRoute.of(context)?.settings.arguments
                as Map<String, dynamic>?;
            return MainScreen(initialPage: args?['initialPage']);
          },
        },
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
          '🚀 SplashScreenWrapper: Initializing auth and FCM before navigation...');

      final authProvider = context.read<AuthProvider>();
      final fcmProvider = context.read<FCMProvider>();

      // Initialize FCM service first
      await fcmProvider.initializeFCM();

      // Initialize auth provider
      await authProvider.initializeAuth();

      debugPrint('🚀 SplashScreenWrapper: Auth initialized');
      debugPrint('🚀 Auth Status: ${authProvider.isLoggedIn}');
      debugPrint('🚀 User: ${authProvider.user?.username}');
      debugPrint('🚀 Has Token: ${authProvider.token != null}');
      debugPrint('🚀 FCM Initialized: ${fcmProvider.isInitialized}');

      // Auto-register FCM token if user is logged in and is regular user
      if (authProvider.isLoggedIn &&
          authProvider.user != null &&
          authProvider.token != null &&
          fcmProvider.isInitialized) {
        final user = authProvider.user!;
        final accessToken = authProvider.token!;

        debugPrint('🤖 Auto-registering FCM token for logged in user...');
        debugPrint('   - NIK: ${user.nik}');
        debugPrint('   - Role: ${user.role}');

        // Register FCM token in background (don't wait for it)
        fcmProvider.autoRegisterAfterLogin(
          accessToken: accessToken,
          nik: user.nik,
          role: user.role,
        );
      }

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

      await authProvider.initializeAuth();

      // Debug: Print auth status after initialization
      debugPrint('📊 === FINAL AUTH STATUS ===');
      debugPrint('Auth Status: ${authProvider.isLoggedIn}');
      debugPrint('Has Token: ${authProvider.token != null}');
      debugPrint('Has User: ${authProvider.user != null}');
      debugPrint('User Role: ${authProvider.user?.role}');
      debugPrint('User isAdmin: ${authProvider.user?.isAdmin()}');
      debugPrint('User isUser: ${authProvider.user?.isUser()}');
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

    debugPrint('🔀 === NAVIGATION DECISION ===');
    debugPrint('User logged in: ${authProvider.isLoggedIn}');
    debugPrint('User is admin: ${authProvider.isAdmin()}');
    debugPrint('============================');

    _hasNavigated = true;

    // Semua user (admin/OPD dan warga) ke MainScreen
    debugPrint('🏃 Navigating to MainScreen');
    _navigateToMainScreen();
  }

  void _navigateToMainScreen() {
    if (!mounted) return;

    debugPrint('🏃‍♀️ Executing navigation to MainScreen...');
    Navigator.of(context).pushReplacementNamed('/');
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
