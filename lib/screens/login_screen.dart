import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:slider_captcha/slider_captcha.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import '../providers/auth_provider.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nikOrEmailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    _nikOrEmailController.addListener(_validateForm);
    _passwordController.addListener(_validateForm);
  }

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
      return 'NIK atau Email tidak boleh kosong';
    }

    // Check if it's NIK (16 digits)
    if (RegExp(r'^\d{16}$').hasMatch(value)) {
      return null; // Valid NIK
    }

    // Check if it's email
    if (RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return null; // Valid email
    }

    return 'Masukkan NIK (16 digit) atau email yang valid';
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }

    if (value.length < 11) {
      return 'Password minimal 12 karakter';
    }

    if (!RegExp(r'(?=.*[a-z])').hasMatch(value)) {
      return 'Password harus mengandung huruf kecil';
    }

    if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) {
      return 'Password harus mengandung huruf besar';
    }

    if (!RegExp(r'(?=.*\d)').hasMatch(value)) {
      return 'Password harus mengandung angka';
    }

    // if (!RegExp(r'(?=.*[@\$!%*?&])').hasMatch(value)) {
    //   return 'Password harus mengandung karakter khusus (@\$!%*?&)';
    // }

    return null;
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    // Show captcha modal first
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
    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(
      _nikOrEmailController.text.trim(),
      _passwordController.text,
    );

    if (mounted) {
      if (success) {
        Navigator.of(context).pop(); // Kembali ke main screen
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login berhasil!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(authProvider.errorMessage ?? 'Login gagal'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showDummyCredentials() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.white,
                AppTheme.lightGrey.withValues(alpha: 0.3),
              ],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            // ignore: prefer_const_literals_to_create_immutables
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.science_outlined,
                  color: AppTheme.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),

              // Title
              const Text(
                'Akun Testing',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
              ),
              const SizedBox(height: 8),

              // Description
              const Text(
                'Gunakan kredensial di bawah untuk pengujian aplikasi',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Credentials cards
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.lightGrey.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.lightGrey.withValues(alpha: 0.5),
                  ),
                ),
                // ignore: prefer_const_constructors, prefer_const_literals_to_create_immutables
                child: Column(
                  // ignore: prefer_const_literals_to_create_immutables
                  children: [
                    // ignore: prefer_const_constructors, prefer_const_literals_to_create_immutables
                    Row(
                      // ignore: prefer_const_literals_to_create_immutables
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          color: AppTheme.primaryRed,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NIK / Email',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                '1234567890123456',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.darkGrey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          color: AppTheme.primaryRed,
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Password',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppTheme.grey,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                'Password123!',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.darkGrey,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Use button
              Container(
                width: double.infinity,
                height: 48,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.primaryRed.withValues(alpha: 0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                      _nikOrEmailController.text = AppConstants.dummyNik;
                      _passwordController.text = AppConstants.dummyPassword;
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: const Center(
                      child: Text(
                        'Gunakan',
                        style: TextStyle(
                          color: AppTheme.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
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
                                      hintText: 'Masukkan NIK atau email',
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

                            // Test account button dengan design lebih subtle
                            Container(
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppTheme.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: AppTheme.primaryRed
                                      .withValues(alpha: 0.2),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppTheme.primaryRed
                                        .withValues(alpha: 0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: _showDummyCredentials,
                                  borderRadius: BorderRadius.circular(16),
                                  child: const Center(
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.science_outlined,
                                          color: AppTheme.primaryRed,
                                          size: 18,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Gunakan Akun Testing',
                                          style: TextStyle(
                                            color: AppTheme.primaryRed,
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

                            const SizedBox(height: 32),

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
