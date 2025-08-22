import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/auth_provider.dart';
import '../providers/fcm_provider.dart';
import '../widgets/captcha_modal.dart';
import '../widgets/saved_account_tile.dart';
import '../models/saved_account_model.dart';
import '../services/saved_accounts_service.dart';
import 'register_screen.dart';
import 'update_profile_screen.dart';
import 'email_verification_screen.dart';
import 'forgot_password_screen.dart';
import 'main_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? prefilledEmail;

  const LoginScreen({super.key, this.prefilledEmail});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nikOrEmailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _usernameFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  bool _obscurePassword = true;
  bool _isFormValid = false;
  bool _rememberMe = false;

  // Biometric state
  bool _isBiometricEnabled = false;
  String? _biometricUsername;
  String _biometricType = 'Biometric';

  // Saved accounts state
  List<SavedAccount> _savedAccounts = [];
  bool _showSavedAccounts = false;

  @override
  void initState() {
    super.initState();
    // Prefill email if provided
    if (widget.prefilledEmail != null) {
      _nikOrEmailController.text = widget.prefilledEmail!;
    }
    _nikOrEmailController.addListener(_validateForm);
    _passwordController.addListener(_validateForm);

    // Initialize biometric state
    _initializeBiometric();

    // Load saved accounts
    _loadSavedAccounts();
  }

  Future<void> _loadSavedAccounts() async {
    final savedAccounts = await SavedAccountsService.getSavedAccounts();
    final rememberedAccount = await SavedAccountsService.getRememberedAccount();

    // Combine saved accounts with remembered account, avoid duplicates
    final allAccounts = <SavedAccount>[];

    // Add remembered account first if exists
    if (rememberedAccount != null) {
      allAccounts.add(rememberedAccount);
    }

    // Add other saved accounts, but skip if already added as remembered
    for (final account in savedAccounts) {
      if (rememberedAccount == null ||
          account.username != rememberedAccount.username) {
        allAccounts.add(account);
      }
    }

    if (mounted) {
      setState(() {
        _savedAccounts = allAccounts;
        _showSavedAccounts = allAccounts.isNotEmpty;
      });
    }
  }

  void _selectSavedAccount(SavedAccount account) async {
    setState(() {
      _nikOrEmailController.text = account.username;
      _rememberMe = account.isRemembered;
      _showSavedAccounts = false;
    });

    // Auto-fill password if this is a remembered account
    if (account.isRemembered) {
      final password =
          await SavedAccountsService.getRememberedPassword(account.username);
      if (password != null && password.isNotEmpty) {
        setState(() {
          _passwordController.text = password;
        });

        // Auto-trigger login since both email and password are filled
        await Future.delayed(const Duration(milliseconds: 300));
        if (mounted && _isFormValid) {
          await _login(); // Langsung panggil login yang sudah handle captcha
        }
        return;
      }
    }

    // If no password available, focus on password field
    if (mounted) {
      FocusScope.of(context).nextFocus();
    }
  }

  void _removeSavedAccount(SavedAccount account) async {
    // Show confirmation dialog
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 28),
              SizedBox(width: 12),
              Text('Konfirmasi Hapus'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Apakah Anda yakin ingin menghapus akun ini dari daftar tersimpan?',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nama: ${account.displayName.isNotEmpty ? account.displayName : account.username}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Username: ${account.username}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppTheme.grey.withValues(alpha: 0.8),
                      ),
                    ),
                    if (account.isRemembered) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryRed.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Akun Diingat',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.primaryRed,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text(
                'Batal',
                style: TextStyle(
                  color: AppTheme.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text(
                  'Hapus',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    // If user confirmed deletion
    if (shouldDelete == true) {
      // Remove from regular saved accounts
      await SavedAccountsService.removeAccount(account.username);

      // If this is a remembered account, also clear it from remembered storage
      if (account.isRemembered) {
        final rememberedAccount =
            await SavedAccountsService.getRememberedAccount();
        if (rememberedAccount != null &&
            rememberedAccount.username == account.username) {
          await SavedAccountsService.clearRememberedAccount();
        }
      }

      await _loadSavedAccounts();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Akun ${account.displayName.isNotEmpty ? account.displayName : account.username} dihapus dari daftar'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  Future<void> _saveAccountAfterLogin(
      String username, String displayName) async {
    await SavedAccountsService.saveAccount(
      username: username,
      displayName: displayName,
      isRemembered: _rememberMe,
      password: _rememberMe
          ? _passwordController.text
          : null, // Save password only if remember me is checked
    );
  }

  Future<void> _initializeBiometric() async {
    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();

    try {
      final isEnabled = await authProvider.isBiometricEnabled();
      final username = await authProvider.getBiometricUsername();
      final typeName = await authProvider.getBiometricTypeName();

      if (mounted) {
        setState(() {
          _isBiometricEnabled = isEnabled;
          _biometricUsername = username;
          _biometricType = typeName;
        });
      }
    } catch (e) {
      // Error initializing biometric - silently fail
    }
  }

  // Check if we should show biometric setup dialog (removed unused method)
  // This logic is now handled directly in login flow

  void _validateForm() {
    final isValid = _nikOrEmailController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _validateNikOrEmail(_nikOrEmailController.text) == null &&
        _validatePassword(_passwordController.text) == null;

    if (isValid != _isFormValid) {
      setState(() {
        _isFormValid = isValid;
      });
    }
  }

  String? _validateNikOrEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'NIK, Email, atau Username tidak boleh kosong';
    }

    // Trim whitespace
    value = value.trim();

    // Check if it's NIK (16 digits)
    if (RegExp(r'^\d{16}$').hasMatch(value)) {
      return null; // Valid NIK
    }

    // Check if it's email
    if (RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return null; // Valid email
    }

    // Accept any other input as username (no additional validation)
    // This allows users to enter username without specific format requirements
    if (value.isNotEmpty) {
      return null; // Valid username
    }

    return 'Masukkan NIK (16 digit), email yang valid, atau username';
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }

    // if (value.length < 11) {
    //   return 'Password minimal 12 karakter';
    // }

    // if (!RegExp(r'(?=.*[a-z])').hasMatch(value)) {
    //   return 'Password harus mengandung huruf kecil';
    // }

    // if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) {
    //   return 'Password harus mengandung huruf besar';
    // }

    // if (!RegExp(r'(?=.*\d)').hasMatch(value)) {
    //   return 'Password harus mengandung angka';
    // }

    // if (!RegExp(r'(?=.*[@\$!%*?&])').hasMatch(value)) {
    //   return 'Password harus mengandung karakter khusus (@\$!%*?&)';
    // }

    return null;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    // Unfocus textfields ketika tombol login ditekan
    _usernameFocusNode.unfocus();
    _passwordFocusNode.unfocus();

    final username = _nikOrEmailController.text.trim();
    final password = _passwordController.text;

    // For user login, check if email needs verification first (perform login without captcha)
    // Check if email needs verification or profile update first (perform login without captcha)
    final authProvider = context.read<AuthProvider>();
    final loginResponse = await authProvider.loginWithResponse(
      username,
      password,
    );

    if (mounted) {
      if (loginResponse.needsEmailVerification) {
        // Status code 403 - Email verification needed, don't show captcha
        _showEmailVerificationDialog();
        return;
      } else if (loginResponse.needsProfileUpdate) {
        // Status code 77 with redirect to webview - Profile update needed, don't show captcha
        _navigateToUpdateProfile();
        return;
      }
    }

    // For other cases, show captcha modal first
    final captchaCompleted = await _showCaptchaModal();

    if (!captchaCompleted) {
      // Captcha not completed, don't proceed with login
      return;
    }

    // Proceed with actual login if captcha is completed
    await _performLogin();
  }

  Future<bool> _showCaptchaModal() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            return CaptchaModal(
              onCaptchaCompleted: () {
                Navigator.of(context).pop(true);
              },
              onCaptchaFailed: () {
                Navigator.of(context).pop(false);
              },
            );
          },
        ) ??
        false;
  }

  Future<void> _performLogin() async {
    final username = _nikOrEmailController.text.trim();
    final password = _passwordController.text;

    // At this point, we know it's not admin login (already checked in _login())
    // Proceed with user login
    final authProvider = context.read<AuthProvider>();
    final loginResponse = await authProvider.loginWithResponse(
      username,
      password,
    );

    if (mounted) {
      if (loginResponse.isSuccess) {
        // Status code 200 - Normal successful login
        // Profile sudah di-fetch di AuthProvider.loginWithResponse()
        final authProvider = context.read<AuthProvider>();

        // Debug: Print routing decision
        debugPrint('🔀 === ROUTING DECISION ===');
        debugPrint('Auth Provider logged in: ${authProvider.isLoggedIn}');
        debugPrint('User: ${authProvider.user?.username}');
        debugPrint('User role: ${authProvider.user?.role}');
        debugPrint('Is Admin: ${authProvider.isAdmin()}');
        debugPrint('Is User: ${authProvider.isUser()}');
        debugPrint('==========================');

        if (mounted) {
          if (authProvider.isAdmin()) {
            // User role is OPD/Admin - navigate to MainScreen dengan profil
            debugPrint('🏃 Navigating to MainScreen with profil (OPD role)');

            // Save account after successful login
            await _saveAccountAfterLogin(
              username,
              authProvider.user?.nama ??
                  authProvider.user?.username ??
                  username,
            );

            if (mounted) {
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/',
                (route) => false,
                arguments: {'initialPage': 'profil'},
              );
            }
          } else {
            // User role is regular user - return to main screen
            debugPrint('🏃 Navigating back to MainScreen (user role)');

            // Save account after successful login
            await _saveAccountAfterLogin(
              username,
              authProvider.user?.nama ??
                  authProvider.user?.username ??
                  username,
            );

            // Auto-register FCM token for regular users
            await _autoRegisterFCMToken(authProvider);

            if (mounted) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const MainScreen(),
                ),
              );
            }
          }

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Login berhasil!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        }
      } else if (loginResponse.needsProfileUpdate) {
        // Status code 403 - Redirect to profile update
        _navigateToUpdateProfile();
      } else if (loginResponse.needsEmailVerification) {
        // Status code 403 - Email verification needed
        _showEmailVerificationDialog();
      } else {
        // Login failed
        _showError(loginResponse.message.isNotEmpty
            ? loginResponse.message
            : 'Login gagal');
      }
    }
  }

  // Biometric login method
  Future<void> _biometricLogin() async {
    final authProvider = context.read<AuthProvider>();

    try {
      final success = await authProvider.loginWithBiometric();

      if (mounted) {
        if (success) {
          // Check user role and navigate accordingly
          // Wait for profile fetch to complete to get accurate role
          await Future.delayed(const Duration(milliseconds: 500));

          if (mounted) {
            if (authProvider.isAdmin()) {
              // User role is OPD/Admin - navigate to MainScreen dengan profil
              debugPrint(
                  '🏃 Navigating to MainScreen with profil (biometric, OPD role)');
              Navigator.of(context).pushNamedAndRemoveUntil(
                '/',
                (route) => false,
                arguments: {'initialPage': 'profil'},
              );
            } else {
              // User role is regular user - return to main screen
              debugPrint(
                  '🏃 Navigating back to MainScreen (biometric, user role)');
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const MainScreen(),
                ),
              );
            }

            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Login biometrik berhasil!'),
                backgroundColor: Colors.green,
              ),
            );
          }
        } else {
          // Reset loading state on biometric login failure
          authProvider.resetLoadingState();

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content:
                  Text(authProvider.errorMessage ?? 'Login biometrik gagal'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        // Reset loading state on biometric login error
        authProvider.resetLoadingState();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error login biometrik: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _navigateToUpdateProfile() {
    Navigator.of(context)
        .push(
      MaterialPageRoute(
        builder: (context) => const UpdateProfileScreen(),
      ),
    )
        .then((_) {
      // Reset loading state when user comes back from update profile screen
      if (mounted) {
        context.read<AuthProvider>().resetLoadingState();
      }
    });
  }

  void _showEmailVerificationDialog() {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
          title: const Row(
            children: [
              Icon(
                Icons.email_outlined,
                color: AppTheme.primaryRed,
                size: 28,
              ),
              SizedBox(width: 12),
              Text(
                'Email Belum Terverifikasi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
              ),
            ],
          ),
          content: const Text(
            'Email Anda belum terverifikasi. Silakan verifikasi email terlebih dahulu untuk dapat masuk ke akun Wargaku.',
            style: TextStyle(
              fontSize: 14,
              color: AppTheme.grey,
              height: 1.5,
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'Nanti',
                style: TextStyle(
                  color: AppTheme.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _navigateToEmailVerificationWithEmail(
                    _nikOrEmailController.text.trim());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryRed,
                foregroundColor: AppTheme.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Verifikasi Email',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    ).then((_) {
      // Reset loading state when dialog is dismissed (by any means)
      if (mounted) {
        context.read<AuthProvider>().resetLoadingState();
      }
    });
  }

  Future<void> _navigateToEmailVerificationWithEmail(String email) async {
    // Extract email if the input is email, otherwise use empty string
    String emailToPass = '';
    if (RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      emailToPass = email;
    }

    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) =>
            EmailVerificationScreen(initialEmail: emailToPass),
      ),
    );

    // If result is true, it means user went back and wants to refresh login
    if (result == true && mounted) {
      // Reset loading state when user comes back from email verification screen
      context.read<AuthProvider>().resetLoadingState();

      // Clear form or refresh state if needed
      setState(() {
        // Could add any refresh logic here
      });
    } else if (mounted) {
      // Also reset loading state if user just navigates back without returning true
      context.read<AuthProvider>().resetLoadingState();
    }
  }

  void _showError(String message) {
    // Reset loading state when showing error
    context.read<AuthProvider>().resetLoadingState();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  @override
  void dispose() {
    _nikOrEmailController.dispose();
    _passwordController.dispose();
    _usernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: [
          // Background dengan gradient dan pattern
          Container(
            decoration: const BoxDecoration(
              gradient: AppTheme.primaryGradient,
            ),
          ),

          // Decorative circles
          Positioned(
            top: -50,
            right: -50,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.white.withValues(alpha: 0.1),
              ),
            ),
          ),
          Positioned(
            bottom: -100,
            left: -100,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.white.withValues(alpha: 0.05),
              ),
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // Header dengan logo dan back button
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.white.withValues(alpha: 0.3),
                          ),
                        ),
                        child: IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back_rounded,
                              color: AppTheme.white),
                        ),
                      ),
                      const Spacer(),
                      // Logo aplikasi dari assets
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.white.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(28),
                          border: Border.all(
                            color: AppTheme.white.withValues(alpha: 0.3),
                            width: 2,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.white.withValues(alpha: 0.2),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            'assets/images/logo.png',
                            width: 48,
                            height: 48,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.lock_outline_rounded,
                                color: AppTheme.white,
                                size: 48,
                              );
                            },
                          ),
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48), // Balance space
                    ],
                  ),
                ),

                // Title section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const Text(
                        'Selamat Datang',
                        style: TextStyle(
                          color: AppTheme.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 2),
                              blurRadius: 4,
                              color: Colors.black26,
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Masuk untuk mengakses layanan digital Pemerintah Kota Surabaya',
                        style: TextStyle(
                          color: AppTheme.white.withValues(alpha: 0.9),
                          fontSize: 16,
                          fontWeight: FontWeight.w400,
                          shadows: const [
                            Shadow(
                              offset: Offset(0, 1),
                              blurRadius: 2,
                              color: Colors.black26,
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Content dengan glassmorphism effect
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      color: AppTheme.white.withValues(alpha: 0.95),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 20,
                          offset: const Offset(0, -5),
                        ),
                        BoxShadow(
                          color: AppTheme.white.withValues(alpha: 0.8),
                          blurRadius: 20,
                          offset: const Offset(0, -10),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(32),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Decorative element
                            Center(
                              child: Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppTheme.primaryRed
                                          .withValues(alpha: 0.3),
                                      AppTheme.primaryRed,
                                      AppTheme.primaryRed
                                          .withValues(alpha: 0.3),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Login title
                            const Text(
                              'Masuk ke Akun Anda',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkGrey,
                                letterSpacing: -0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),

                            // NIK or Email field dengan label di luar
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'NIK / Email / Username',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.darkGrey,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGrey
                                        .withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppTheme.lightGrey
                                          .withValues(alpha: 0.5),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.03),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: TextFormField(
                                    controller: _nikOrEmailController,
                                    focusNode: _usernameFocusNode,
                                    validator: _validateNikOrEmail,
                                    keyboardType: TextInputType.text,
                                    decoration: InputDecoration(
                                      hintText:
                                          'Masukkan NIK / Email / username',
                                      hintStyle: TextStyle(
                                        color: AppTheme.grey
                                            .withValues(alpha: 0.7),
                                        fontSize: 14,
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.person_outline_rounded,
                                        color: AppTheme.grey,
                                        size: 20,
                                      ),
                                      border: const OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(16)),
                                        borderSide: BorderSide.none,
                                      ),
                                      enabledBorder: const OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(16)),
                                        borderSide: BorderSide.none,
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(16)),
                                        borderSide: BorderSide(
                                          color: AppTheme.primaryRed
                                              .withValues(alpha: 0.5),
                                          width: 2,
                                        ),
                                      ),
                                      errorBorder: const OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(16)),
                                        borderSide: BorderSide(
                                          color: Colors.red,
                                          width: 1,
                                        ),
                                      ),
                                      focusedErrorBorder:
                                          const OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(16)),
                                        borderSide: BorderSide(
                                          color: Colors.red,
                                          width: 2,
                                        ),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.transparent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Password field dengan label di luar
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Password',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.darkGrey,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGrey
                                        .withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppTheme.lightGrey
                                          .withValues(alpha: 0.5),
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.03),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: TextFormField(
                                    controller: _passwordController,
                                    focusNode: _passwordFocusNode,
                                    validator: _validatePassword,
                                    obscureText: _obscurePassword,
                                    decoration: InputDecoration(
                                      hintText: 'Masukkan password',
                                      hintStyle: TextStyle(
                                        color: AppTheme.grey
                                            .withValues(alpha: 0.7),
                                        fontSize: 14,
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.lock_outline_rounded,
                                        color: AppTheme.grey,
                                        size: 20,
                                      ),
                                      suffixIcon: IconButton(
                                        icon: Icon(
                                          _obscurePassword
                                              ? Icons.visibility_off_rounded
                                              : Icons.visibility_rounded,
                                          color: AppTheme.grey,
                                          size: 20,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            _obscurePassword =
                                                !_obscurePassword;
                                          });
                                        },
                                      ),
                                      border: const OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(16)),
                                        borderSide: BorderSide.none,
                                      ),
                                      enabledBorder: const OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(16)),
                                        borderSide: BorderSide.none,
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: const BorderRadius.all(
                                            Radius.circular(16)),
                                        borderSide: BorderSide(
                                          color: AppTheme.primaryRed
                                              .withValues(alpha: 0.5),
                                          width: 2,
                                        ),
                                      ),
                                      errorBorder: const OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(16)),
                                        borderSide: BorderSide(
                                          color: Colors.red,
                                          width: 1,
                                        ),
                                      ),
                                      focusedErrorBorder:
                                          const OutlineInputBorder(
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(16)),
                                        borderSide: BorderSide(
                                          color: Colors.red,
                                          width: 2,
                                        ),
                                      ),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 16,
                                      ),
                                      filled: true,
                                      fillColor: Colors.transparent,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Remember Me checkbox - simplified
                            Row(
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  onChanged: (bool? value) {
                                    setState(() {
                                      _rememberMe = value ?? false;
                                    });
                                  },
                                  activeColor: AppTheme.primaryRed,
                                  checkColor: Colors.white,
                                ),
                                const Text(
                                  'Ingat Saya',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.darkGrey,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Login button dengan design baru
                            Consumer<AuthProvider>(
                              builder: (context, authProvider, child) {
                                return Container(
                                  height: 56,
                                  decoration: BoxDecoration(
                                    gradient:
                                        _isFormValid && !authProvider.isLoading
                                            ? AppTheme.primaryGradient
                                            : LinearGradient(
                                                colors: [
                                                  AppTheme.grey
                                                      .withValues(alpha: 0.5),
                                                  AppTheme.grey
                                                      .withValues(alpha: 0.3),
                                                ],
                                              ),
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow:
                                        _isFormValid && !authProvider.isLoading
                                            ? [
                                                BoxShadow(
                                                  color: AppTheme.primaryRed
                                                      .withValues(alpha: 0.3),
                                                  blurRadius: 20,
                                                  offset: const Offset(0, 8),
                                                ),
                                              ]
                                            : [],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      onTap: (_isFormValid &&
                                              !authProvider.isLoading)
                                          ? _login
                                          : null,
                                      borderRadius: BorderRadius.circular(16),
                                      child: Center(
                                        child: authProvider.isLoading
                                            ? const SizedBox(
                                                width: 24,
                                                height: 24,
                                                child:
                                                    CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                          Color>(
                                                    AppTheme.white,
                                                  ),
                                                ),
                                              )
                                            : const Text(
                                                'Masuk',
                                                style: TextStyle(
                                                  color: AppTheme.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),

                            const SizedBox(height: 20),

                            // Biometric login button (only show if enabled)
                            if (_isBiometricEnabled) ...[
                              Consumer<AuthProvider>(
                                builder: (context, authProvider, child) {
                                  return Container(
                                    width: double.infinity,
                                    height: 56,
                                    margin: const EdgeInsets.symmetric(
                                        horizontal: 0),
                                    child: InkWell(
                                      onTap: authProvider.isLoading
                                          ? null
                                          : _biometricLogin,
                                      borderRadius: BorderRadius.circular(16),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          gradient: AppTheme.primaryGradient,
                                          borderRadius:
                                              BorderRadius.circular(16),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.primaryRed
                                                  .withValues(alpha: 0.3),
                                              blurRadius: 12,
                                              offset: const Offset(0, 6),
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                              Icons.fingerprint,
                                              color: Colors.white,
                                              size: 28,
                                            ),
                                            const SizedBox(width: 12),
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Masuk dengan $_biometricType',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                    letterSpacing: 0.5,
                                                  ),
                                                ),
                                                if (_biometricUsername != null)
                                                  Text(
                                                    _biometricUsername!,
                                                    style: TextStyle(
                                                      color: Colors.white
                                                          .withValues(
                                                              alpha: 0.9),
                                                      fontSize: 13,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(height: 20),
                            ],

                            // Forgot password link dengan design yang menarik
                            Container(
                              margin: const EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.white,
                                    borderRadius: BorderRadius.circular(25),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppTheme.primaryRed
                                            .withValues(alpha: 0.1),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                    border: Border.all(
                                      color: AppTheme.primaryRed
                                          .withValues(alpha: 0.2),
                                      width: 1,
                                    ),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(25),
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                ForgotPasswordScreen(
                                              initialEmail:
                                                  _nikOrEmailController.text
                                                          .contains('@')
                                                      ? _nikOrEmailController
                                                          .text
                                                          .trim()
                                                      : null,
                                            ),
                                          ),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                          vertical: 12,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.lock_reset,
                                              size: 18,
                                              color: AppTheme.primaryRed
                                                  .withValues(alpha: 0.8),
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              'Lupa Password?',
                                              style: TextStyle(
                                                color: AppTheme.primaryRed
                                                    .withValues(alpha: 0.8),
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Saved accounts section
                            if (_showSavedAccounts &&
                                _savedAccounts.isNotEmpty) ...[
                              const SizedBox(height: 24),
                              Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color:
                                      AppTheme.lightGrey.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppTheme.lightGrey
                                        .withValues(alpha: 0.4),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            gradient: AppTheme.primaryGradient,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                          ),
                                          child: const Icon(
                                            Icons.people_outline,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Akun Tersimpan',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: AppTheme.darkGrey,
                                                ),
                                              ),
                                              Text(
                                                'Pilih akun untuk login cepat',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.grey
                                                      .withValues(alpha: 0.8),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            setState(() {
                                              _showSavedAccounts = false;
                                            });
                                          },
                                          icon: Icon(
                                            Icons.keyboard_arrow_up,
                                            color: AppTheme.grey
                                                .withValues(alpha: 0.6),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    ListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: _savedAccounts.length,
                                      itemBuilder: (context, index) {
                                        final account = _savedAccounts[index];
                                        return SavedAccountTile(
                                          account: account,
                                          onTap: () =>
                                              _selectSavedAccount(account),
                                          onRemove: () =>
                                              _removeSavedAccount(account),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ] else if (_savedAccounts.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Center(
                                child: TextButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _showSavedAccounts = true;
                                    });
                                  },
                                  icon: Icon(
                                    Icons.people_outline,
                                    size: 16,
                                    color: AppTheme.primaryRed
                                        .withValues(alpha: 0.8),
                                  ),
                                  label: Text(
                                    'Tampilkan ${_savedAccounts.length} akun tersimpan',
                                    style: TextStyle(
                                      color: AppTheme.primaryRed
                                          .withValues(alpha: 0.8),
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            ],

                            // Register link dengan design baru di bawah
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color:
                                    AppTheme.lightGrey.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      AppTheme.lightGrey.withValues(alpha: 0.5),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text(
                                    'Belum punya akun? ',
                                    style: TextStyle(
                                      color: AppTheme.grey,
                                      fontSize: 14,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const RegisterScreen(),
                                        ),
                                      );
                                    },
                                    child: const Text(
                                      'Daftar Sekarang',
                                      style: TextStyle(
                                        color: AppTheme.primaryRed,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Auto-register FCM token for regular users after successful login
  Future<void> _autoRegisterFCMToken(AuthProvider authProvider) async {
    try {
      if (!mounted) return;

      final fcmProvider = context.read<FCMProvider>();
      final user = authProvider.user;
      final accessToken = authProvider.token;

      if (user == null || accessToken == null) {
        debugPrint('❌ Cannot register FCM: Missing user or token');
        return;
      }

      // Only register for regular users, not OPD
      if (user.role.toLowerCase() != 'user') {
        debugPrint('🔔 Skipping FCM registration - Role is: ${user.role}');
        return;
      }

      debugPrint('🤖 Auto-registering FCM token after login...');
      debugPrint('   - NIK: ${user.nik}');
      debugPrint('   - Role: ${user.role}');

      // Register FCM token in background
      fcmProvider.autoRegisterAfterLogin(
        accessToken: accessToken,
        nik: user.nik,
        role: user.role,
      );
    } catch (e) {
      debugPrint('❌ Error during FCM auto-registration: $e');
    }
  }
}
