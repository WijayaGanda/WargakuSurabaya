import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../utils/app_theme.dart';
import '../services/api_service.dart';
import '../models/nik_data_model.dart';
import '../widgets/terms_and_conditions_modal.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nikController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isFormValid = false;
  bool _nikValidated = false;
  bool _isCheckingNik = false;
  bool _isRegistering = false; // Tambahkan state loading untuk registrasi
  bool _termsAccepted = false; // State untuk checkbox persetujuan ketentuan
  String? _detectedName;
  NikData? _nikData;
  final ApiService _apiService = ApiService();

  // State untuk validasi realtime
  String? _emailError;
  String? _phoneError;
  String? _passwordError;
  String? _confirmPasswordError;

  @override
  void initState() {
    super.initState();
    _nikController.addListener(_validateForm);
    _emailController.addListener(_validateForm);
    _phoneController.addListener(_validateForm);
    _passwordController.addListener(_validateForm);
    _confirmPasswordController.addListener(_validateForm);
    _nikController.addListener(_checkNik);

    // Tambahkan listener untuk validasi realtime
    _emailController.addListener(_validateEmailRealtime);
    _phoneController.addListener(_validatePhoneRealtime);
    _passwordController.addListener(_validatePasswordRealtime);
    _confirmPasswordController.addListener(_validateConfirmPasswordRealtime);
  }

  void _validateForm() {
    final isValid = _nikController.text.isNotEmpty &&
        _emailController.text.isNotEmpty &&
        _phoneController.text.isNotEmpty &&
        _passwordController.text.isNotEmpty &&
        _confirmPasswordController.text.isNotEmpty &&
        _validateNik(_nikController.text) == null &&
        _validateEmail(_emailController.text) == null &&
        _validatePhone(_phoneController.text) == null &&
        _validatePassword(_passwordController.text) == null &&
        _validateConfirmPassword(_confirmPasswordController.text) == null &&
        _nikValidated &&
        _termsAccepted && // Harus menyetujui ketentuan layanan
        !_isCheckingNik; // Tidak valid jika sedang mengecek NIK

    if (isValid != _isFormValid) {
      setState(() {
        _isFormValid = isValid;
      });
    }
  }

  void _checkNik() async {
    final nik = _nikController.text;
    if (nik.length == 16 && RegExp(r'^\d{16}$').hasMatch(nik)) {
      setState(() {
        _isCheckingNik = true;
        _detectedName = null;
        _nikValidated = false;
        _nikData = null;
      });

      try {
        final result = await _apiService.cekNik(nik);
        if (result != null) {
          final nikData = NikData.fromJson(result);
          setState(() {
            _detectedName = nikData.namaLengkap;
            _nikValidated = true;
            _nikData = nikData;
            _isCheckingNik = false;
          });
        } else {
          setState(() {
            _detectedName = null;
            _nikValidated = false;
            _nikData = null;
            _isCheckingNik = false;
          });
        }
      } catch (e) {
        setState(() {
          _detectedName = null;
          _nikValidated = false;
          _nikData = null;
          _isCheckingNik = false;
        });
      }
    } else {
      setState(() {
        _detectedName = null;
        _nikValidated = false;
        _nikData = null;
        _isCheckingNik = false;
      });
    }
  }

  String _censorName(String name) {
    final words = name.split(' ');
    if (words.isEmpty) return name;

    if (words.length == 1) {
      // Jika hanya 1 kata, tampilkan 3 huruf pertama + *
      if (words[0].length <= 3) return words[0];
      return '${words[0].substring(0, 3)}***';
    }

    // Jika lebih dari 1 kata, tampilkan kata pertama + ***
    return '${words[0]} ***';
  }

  // Validasi realtime untuk email
  void _validateEmailRealtime() {
    setState(() {
      // Tampilkan error segera jika ada input
      _emailError = _validateEmail(_emailController.text);
    });
  }

  // Validasi realtime untuk phone
  void _validatePhoneRealtime() {
    setState(() {
      // Tampilkan error segera jika ada input
      _phoneError = _validatePhone(_phoneController.text);
    });
  }

  // Validasi realtime untuk password
  void _validatePasswordRealtime() {
    setState(() {
      // Tampilkan error segera jika ada input
      _passwordError = _validatePassword(_passwordController.text);
    });
  }

  // Validasi realtime untuk confirm password
  void _validateConfirmPasswordRealtime() {
    setState(() {
      // Tampilkan error segera jika ada input
      _confirmPasswordError =
          _validateConfirmPassword(_confirmPasswordController.text);
    });
  }

  String? _validateNik(String? value) {
    if (value == null || value.isEmpty) {
      return 'NIK tidak boleh kosong';
    }
    if (!RegExp(r'^\d{16}$').hasMatch(value)) {
      return 'NIK harus terdiri dari 16 digit angka';
    }
    if (!_nikValidated) {
      return 'NIK tidak ditemukan dalam database';
    }
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email tidak boleh kosong';
    }
    if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nomor telepon tidak boleh kosong';
    }

    // Hapus spasi dan karakter non-digit
    String cleanValue = value.replaceAll(RegExp(r'[^\d]'), '');

    // Validasi format nomor telepon Indonesia
    if (cleanValue.startsWith('08')) {
      // Format 08xxxxxxxxx (10-13 digit)
      if (cleanValue.length < 10 || cleanValue.length > 13) {
        return 'Nomor telepon harus 10-13 digit (08xxxxxxxxx)';
      }
    } else if (cleanValue.startsWith('628')) {
      // Format 628xxxxxxxxx (12-15 digit)
      if (cleanValue.length < 12 || cleanValue.length > 15) {
        return 'Nomor telepon tidak valid';
      }
    } else if (cleanValue.startsWith('+628')) {
      // Format +628xxxxxxxxx (13-16 digit)
      if (cleanValue.length < 13 || cleanValue.length > 16) {
        return 'Nomor telepon tidak valid';
      }
    } else {
      return 'Nomor telepon harus dimulai dengan 08 (contoh: 08123456789)';
    }

    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }

    List<String> errors = [];

    if (value.length < 12) {
      errors.add('minimal 12 karakter');
    }

    if (!RegExp(r'(?=.*[a-z])').hasMatch(value)) {
      errors.add('huruf kecil');
    }

    if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) {
      errors.add('huruf besar');
    }

    if (!RegExp(r'(?=.*\d)').hasMatch(value)) {
      errors.add('angka');
    }

    if (!RegExp(r'(?=.*[@\$!%*?&])').hasMatch(value)) {
      errors.add('simbol (@\$!%*?&)');
    }

    if (errors.isNotEmpty) {
      return 'Password harus mengandung: ${errors.join(', ')}';
    }

    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password tidak boleh kosong';
    }
    if (value != _passwordController.text) {
      return 'Konfirmasi password tidak sama dengan password';
    }
    return null;
  }

  void _showTermsAndConditions() {
    TermsAndConditionsModal.show(
      context,
      isPrivacyPolicy:
          false, // Menampilkan ketentuan layanan, bukan kebijakan privasi
    );
  }

  Future<void> _register() async {
    if (!_formKey.currentState!.validate() || _nikData == null) return;

    setState(() {
      _isRegistering = true; // Set loading state
    });

    try {
      final result = await _apiService.register(
        user: _emailController.text.trim(),
        password: _passwordController.text,
        cpassword: _confirmPasswordController.text,
        name: _nikData!.namaLengkap,
        phone: _phoneController.text.trim(),
        tanggalLahir: _nikData!.tglLahir,
        alamat: _nikData!.alamat,
        idKecamatanMc: _nikData!.idKecamatanMc, // Kembali ke ID
        idKelurahanMc: _nikData!.idKelurahanMc, // Kembali ke ID
        nik: _nikController.text,
        jenisKelamin: _nikData!.jenisKelaminCode,
      );

      if (mounted) {
        setState(() {
          _isRegistering = false; // Reset loading state
        });

        if (result['success'] == true) {
          // Show success dialog with auto-fill login option
          _showSuccessDialog();
        } else {
          // Show error dialog
          _showErrorDialog(result['message'] ?? 'Registrasi gagal');
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isRegistering = false; // Reset loading state
        });
        _showErrorDialog('Terjadi kesalahan: $e');
      }
    }
  }

  void _showSuccessDialog() {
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
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: AppTheme.white,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Registrasi Berhasil!',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Akun Anda telah berhasil didaftarkan. Silakan login untuk melanjutkan.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                height: 44,
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop(); // Close success dialog
                      // Navigate back to login with prefilled email
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => LoginScreen(
                            prefilledEmail: _emailController.text.trim(),
                          ),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: const Center(
                      child: Text(
                        'Login Sekarang',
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

  void _showErrorDialog(String message) {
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
            color: AppTheme.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.error_rounded,
                  color: Colors.red,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Registrasi Gagal',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: AppTheme.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Tutup',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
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
    _nikController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData prefixIcon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    List<TextInputFormatter>? inputFormatters,
    String? realtimeError,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppTheme.darkGrey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.lightGrey.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppTheme.lightGrey.withValues(alpha: 0.5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextFormField(
            controller: controller,
            validator: validator,
            keyboardType: keyboardType,
            obscureText: obscureText,
            inputFormatters: inputFormatters,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: AppTheme.grey.withValues(alpha: 0.7),
                fontSize: 14,
              ),
              prefixIcon: Icon(
                prefixIcon,
                color: AppTheme.grey,
                size: 20,
              ),
              suffixIcon: suffixIcon,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: AppTheme.primaryRed.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 1,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(
                  color: Colors.red,
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
              filled: true,
              fillColor: Colors.transparent,
            ),
          ),
        ),
        // Tampilkan error message realtime hanya jika field tidak kosong
        if (realtimeError != null && controller.text.isNotEmpty) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 16,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    realtimeError,
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                                Icons.person_add_rounded,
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
                        'Daftar Akun Baru',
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
                        'Bergabunglah dengan layanan digital Pemerintah Kota Surabaya',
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

                            // Register title
                            const Text(
                              'Buat Akun Anda',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkGrey,
                                letterSpacing: -0.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),

                            // NIK field
                            _buildTextField(
                              controller: _nikController,
                              label: 'Nomor Induk Kependudukan (NIK)',
                              hint: 'Masukkan 16 digit NIK',
                              prefixIcon: Icons.badge_outlined,
                              validator: _validateNik,
                              keyboardType: TextInputType.number,
                              realtimeError:
                                  null, // Tidak ada validasi realtime untuk NIK
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(16),
                              ],
                            ),

                            // NIK validation info - hanya tampilkan loading atau error
                            if (_nikController.text.length == 16 &&
                                (_isCheckingNik || !_nikValidated)) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: _isCheckingNik
                                      ? Colors.blue.withValues(alpha: 0.1)
                                      : Colors.orange.withValues(alpha: 0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _isCheckingNik
                                        ? Colors.blue.withValues(alpha: 0.3)
                                        : Colors.orange.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    if (_isCheckingNik)
                                      const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          valueColor:
                                              AlwaysStoppedAnimation<Color>(
                                                  Colors.blue),
                                        ),
                                      )
                                    else
                                      const Icon(
                                        Icons.warning_outlined,
                                        color: Colors.orange,
                                        size: 20,
                                      ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _isCheckingNik
                                                ? 'Memeriksa NIK...'
                                                : 'NIK Tidak Ditemukan',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: _isCheckingNik
                                                  ? Colors.blue
                                                  : Colors.orange,
                                              fontSize: 14,
                                            ),
                                          ),
                                          if (_isCheckingNik) ...[
                                            const SizedBox(height: 4),
                                            const Text(
                                              'Memverifikasi data NIK...',
                                              style: TextStyle(
                                                color: AppTheme.grey,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ] else if (!_nikValidated) ...[
                                            const SizedBox(height: 4),
                                            const Text(
                                              'NIK tidak terdaftar dalam database',
                                              style: TextStyle(
                                                color: AppTheme.grey,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            // Tampilkan pesan selamat datang jika NIK berhasil divalidasi
                            if (_nikValidated && _detectedName != null) ...[
                              const SizedBox(height: 20),
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.green.withValues(alpha: 0.1),
                                      AppTheme.primaryRed
                                          .withValues(alpha: 0.05),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Colors.green.withValues(alpha: 0.3),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.green.withValues(alpha: 0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.check_circle_rounded,
                                        color: Colors.green,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Halo ${_censorName(_detectedName!)},',
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.green,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          const Text(
                                            'data Anda ditemukan. Silakan lengkapi informasi berikut untuk mendaftar.',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppTheme.darkGrey,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            // Field input user hanya muncul jika NIK sudah divalidasi
                            if (_nikValidated) ...[
                              const SizedBox(height: 20),

                              // Email field
                              _buildTextField(
                                controller: _emailController,
                                label: 'Email',
                                hint: 'Masukkan alamat email',
                                prefixIcon: Icons.email_outlined,
                                validator: _validateEmail,
                                keyboardType: TextInputType.emailAddress,
                                realtimeError: _emailError,
                              ),

                              const SizedBox(height: 20),

                              // Phone field
                              _buildTextField(
                                controller: _phoneController,
                                label: 'Nomor Telepon',
                                hint: 'Contoh: 08123456789',
                                prefixIcon: Icons.phone_outlined,
                                validator: _validatePhone,
                                keyboardType: TextInputType.phone,
                                realtimeError: _phoneError,
                              ),

                              const SizedBox(height: 20),

                              // Password field
                              _buildTextField(
                                controller: _passwordController,
                                label: 'Password',
                                hint:
                                    'Min 12 karakter, huruf besar/kecil, angka, simbol',
                                prefixIcon: Icons.lock_outline_rounded,
                                validator: _validatePassword,
                                obscureText: _obscurePassword,
                                realtimeError: _passwordError,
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
                                      _obscurePassword = !_obscurePassword;
                                    });
                                  },
                                ),
                              ),

                              const SizedBox(height: 20),

                              // Confirm Password field
                              _buildTextField(
                                controller: _confirmPasswordController,
                                label: 'Konfirmasi Password',
                                hint: 'Masukkan ulang password',
                                prefixIcon: Icons.lock_outline_rounded,
                                validator: _validateConfirmPassword,
                                obscureText: _obscureConfirmPassword,
                                realtimeError: _confirmPasswordError,
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscureConfirmPassword
                                        ? Icons.visibility_off_rounded
                                        : Icons.visibility_rounded,
                                    color: AppTheme.grey,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() {
                                      _obscureConfirmPassword =
                                          !_obscureConfirmPassword;
                                    });
                                  },
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Terms and Conditions Checkbox
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color:
                                      AppTheme.lightGrey.withValues(alpha: 0.3),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppTheme.lightGrey
                                        .withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Transform.scale(
                                      scale: 1.2,
                                      child: Checkbox(
                                        value: _termsAccepted,
                                        onChanged: (value) {
                                          setState(() {
                                            _termsAccepted = value ?? false;
                                          });
                                          _validateForm();
                                        },
                                        activeColor: AppTheme.primaryRed,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(4),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Saya menyetujui ',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppTheme.darkGrey,
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap: _showTermsAndConditions,
                                            child: const Text(
                                              'Ketentuan Layanan',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppTheme.primaryRed,
                                                fontWeight: FontWeight.bold,
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationColor:
                                                    AppTheme.primaryRed,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          const Text(
                                            'yang berlaku untuk penggunaan aplikasi ini.',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppTheme.grey,
                                              height: 1.3,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 32),

                            // Register button
                            Container(
                              height: 56,
                              decoration: BoxDecoration(
                                gradient: _isFormValid
                                    ? AppTheme.primaryGradient
                                    : LinearGradient(
                                        colors: [
                                          AppTheme.grey.withValues(alpha: 0.5),
                                          AppTheme.grey.withValues(alpha: 0.3),
                                        ],
                                      ),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: _isFormValid
                                    ? [
                                        BoxShadow(
                                          color: AppTheme.primaryRed
                                              .withValues(alpha: 0.4),
                                          blurRadius: 16,
                                          offset: const Offset(0, 6),
                                        ),
                                        BoxShadow(
                                          color: AppTheme.primaryRed
                                              .withValues(alpha: 0.2),
                                          blurRadius: 32,
                                          offset: const Offset(0, 12),
                                        ),
                                      ]
                                    : [
                                        BoxShadow(
                                          color: Colors.black
                                              .withValues(alpha: 0.1),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  onTap: (_isFormValid && !_isRegistering)
                                      ? _register
                                      : null,
                                  borderRadius: BorderRadius.circular(16),
                                  child: Center(
                                    child: _isRegistering
                                        ? const SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                AppTheme.white,
                                              ),
                                            ),
                                          )
                                        : const Text(
                                            'Daftar',
                                            style: TextStyle(
                                              color: AppTheme.white,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // Login link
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
                                    'Sudah punya akun? ',
                                    style: TextStyle(
                                      color: AppTheme.grey,
                                      fontSize: 14,
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () => Navigator.of(context).pop(),
                                    child: const Text(
                                      'Masuk Sekarang',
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

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
