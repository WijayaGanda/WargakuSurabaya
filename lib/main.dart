import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'utils/app_theme.dart';
import 'utils/constants.dart';
import 'providers/auth_provider.dart';
import 'providers/layanan_provider.dart';
import 'providers/agenda_provider.dart';
import 'providers/keluhan_provider.dart';
import 'providers/update_profile_provider.dart';
import 'services/connectivity_service.dart';
import 'services/storage_service.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id', null);

  runApp(const MyApp());
}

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
        ChangeNotifierProvider(create: (_) => UpdateProfileProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        home: const AppInitializer(),
      ),
    );
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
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
      debugPrint('Token: ${authProvider.token}');
      debugPrint('==========================');
    }

    // Small delay for smooth transition
    if (mounted) {
      await Future.delayed(const Duration(milliseconds: 500));

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const SplashScreen()),
        );
      }
    }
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
