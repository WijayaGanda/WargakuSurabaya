import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:slider_captcha/slider_captcha.dart';
import '../admin/screens/admin_main_screen.dart';
import '../utils/app_theme.dart';
import '../providers/auth_provider.dart';
import '../admin/providers/admin_auth_provider.dart';
import 'register_screen.dart';
import 'update_profile_screen.dart';
import 'email_verification_screen.dart';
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
  bool _obscurePassword = true;
  bool _isFormValid = false;

  // Biometric state
  bool _isBiometricEnabled = false;
  String? _biometricUsername;
  String _biometricType = 'Biometric';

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
    final username = _nikOrEmailController.text.trim();
    final password = _passwordController.text;

    // Check if this is admin login first
    if (AdminAuthProvider.isAdminUsername(username)) {
      final adminAuthProvider = context.read<AdminAuthProvider>();

      try {
        final success = await adminAuthProvider.loginAdmin(username, password);

        if (mounted) {
          if (success) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const AdminMainScreen(),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    Text(adminAuthProvider.errorMessage ?? 'Login admin gagal'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
        return;
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error login admin: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }
    }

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
        // Status code 403 with redirect to webview - Profile update needed, don't show captcha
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
            return _CaptchaModal(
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
            // User role is OPD/Admin - navigate to admin dashboard
            debugPrint('🏃 Navigating to AdminMainScreen (OPD role)');
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const AdminMainScreen(),
              ),
            );
          } else {
            // User role is regular user - return to main screen
            debugPrint('🏃 Navigating back to MainScreen (user role)');
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const MainScreen(),
              ),
            );
          }

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login berhasil!'),
              backgroundColor: Colors.green,
            ),
          );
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
              // User role is OPD/Admin - navigate to admin dashboard
              debugPrint(
                  '🏃 Navigating to AdminMainScreen (biometric, OPD role)');
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const AdminMainScreen(),
                ),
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
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const UpdateProfileScreen(),
      ),
    );
  }

  void _showEmailVerificationDialog() {
    showDialog(
      context: context,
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
    );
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
      // Clear form or refresh state if needed
      setState(() {
        // Could add any refresh logic here
      });
    }
  }

  void _showError(String message) {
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
                                  'NIK atau Email',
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
                                    validator: _validateNikOrEmail,
                                    keyboardType: TextInputType.text,
                                    decoration: InputDecoration(
                                      hintText:
                                          'Masukkan NIK, email, atau username',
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
                              child: Row(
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
}

class _CaptchaModal extends StatefulWidget {
  final VoidCallback onCaptchaCompleted;
  final VoidCallback onCaptchaFailed;

  const _CaptchaModal({
    required this.onCaptchaCompleted,
    required this.onCaptchaFailed,
  });

  @override
  State<_CaptchaModal> createState() => _CaptchaModalState();
}

class _CaptchaModalState extends State<_CaptchaModal> {
  final SliderController _sliderController = SliderController();
  bool _isLoading = false;
  String? _errorMessage;
  int _attemptCount = 0;
  static const int _maxAttempts = 5;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: AppTheme.lightGradient,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Verifikasi Keamanan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: const Icon(
                    Icons.close,
                    color: AppTheme.grey,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Description
            const Text(
              'Silakan geser slider untuk memverifikasi bahwa Anda bukan robot',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.darkGrey,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 24),

            // Captcha Slider
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: AppTheme.white,
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.grey.withValues(alpha: 0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: SliderCaptcha(
                controller: _sliderController,
                colorBar: AppTheme.primaryRed,
                colorCaptChar: AppTheme.white,
                image: _buildCaptchaImage(),
                onConfirm: (value) async {
                  // Prevent multiple attempts while processing
                  if (_isLoading) return;

                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                    _attemptCount++;
                  });

                  // Simulate verification delay
                  await Future.delayed(const Duration(milliseconds: 1000));

                  if (mounted) {
                    setState(() {
                      _isLoading = false;
                    });

                    // Check if max attempts reached
                    if (_attemptCount >= _maxAttempts) {
                      setState(() {
                        _errorMessage =
                            'Terlalu banyak percobaan. Silakan tutup modal dan coba lagi.';
                      });

                      // Auto close after showing max attempts message
                      Future.delayed(const Duration(seconds: 3), () {
                        if (mounted) {
                          widget.onCaptchaFailed();
                        }
                      });
                      return;
                    }

                    // Add random failure for demonstration (30% chance to fail)
                    final random = DateTime.now().millisecondsSinceEpoch % 10;
                    final shouldFail = random < 3; // 30% chance to fail

                    if (value && !shouldFail) {
                      // Success - call the completion callback
                      await Future.delayed(const Duration(milliseconds: 300));
                      if (mounted) {
                        widget.onCaptchaCompleted();
                      }
                    } else {
                      // Failed - show error and reset
                      final remainingAttempts = _maxAttempts - _attemptCount;
                      setState(() {
                        _errorMessage = shouldFail
                            ? 'Verifikasi gagal. Sisa percobaan: $remainingAttempts'
                            : 'Captcha tidak selesai. Geser slider hingga ujung. Sisa percobaan: $remainingAttempts';
                      });

                      // Reset the slider after a delay
                      Future.delayed(const Duration(milliseconds: 2000), () {
                        if (mounted) {
                          _sliderController.create();
                          setState(() {
                            _errorMessage = null;
                          });
                        }
                      });
                    }
                  }
                },
                captchaSize: 30,
              ),
            ),

            const SizedBox(height: 20),

            // Error message
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            // Loading indicator
            else if (_isLoading)
              const Column(
                children: [
                  CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Memverifikasi...',
                    style: TextStyle(
                      color: AppTheme.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              )
            else
              const Text(
                'Geser slider dari kiri ke kanan untuk melanjutkan',
                style: TextStyle(
                  color: AppTheme.grey,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),

            const SizedBox(height: 16),

            // Reset button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: _isLoading
                      ? null
                      : () {
                          _sliderController.create();
                          setState(() {
                            _errorMessage = null;
                            _attemptCount = 0; // Reset attempt count
                          });
                        },
                  icon: Icon(
                    Icons.refresh,
                    color: _isLoading ? AppTheme.grey : AppTheme.primaryRed,
                    size: 18,
                  ),
                  label: Text(
                    'Reset Captcha',
                    style: TextStyle(
                      color: _isLoading ? AppTheme.grey : AppTheme.primaryRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                // Help button
                TextButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Geser slider dari kiri ke kanan untuk verifikasi'),
                        duration: Duration(seconds: 3),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.help_outline,
                    color: AppTheme.grey,
                    size: 18,
                  ),
                  label: const Text(
                    'Bantuan',
                    style: TextStyle(
                      color: AppTheme.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCaptchaImage() {
    return Container(
      width: 280,
      height: 150,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryRed.withValues(alpha: 0.1),
            AppTheme.primaryPink.withValues(alpha: 0.1),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned.fill(
            child: CustomPaint(
              painter: _CaptchaPatternPainter(),
            ),
          ),

          // Center content
          const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.security,
                  size: 40,
                  color: AppTheme.primaryRed,
                ),
                SizedBox(height: 8),
                Text(
                  'WARGAKU',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryRed,
                    letterSpacing: 2,
                  ),
                ),
                Text(
                  'Verifikasi Keamanan',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CaptchaPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppTheme.primaryRed.withValues(alpha: 0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    // Draw grid pattern
    for (double i = 0; i < size.width; i += 20) {
      canvas.drawLine(
        Offset(i, 0),
        Offset(i, size.height),
        paint,
      );
    }

    for (double i = 0; i < size.height; i += 20) {
      canvas.drawLine(
        Offset(0, i),
        Offset(size.width, i),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
