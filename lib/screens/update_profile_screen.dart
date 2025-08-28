import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/update_profile_provider.dart';
import '../utils/app_theme.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPhoneEdited = false;
  String _originalPassword = '';
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(_onPhoneChanged);

    // Fetch profile data when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<UpdateProfileProvider>().fetchProfile();
      _loadMaskedPassword();
    });
  }

  void _goBackToLogin() {
    Navigator.of(context).pop(true); // Return true to indicate refresh needed
  }

  Future<void> _loadMaskedPassword() async {
    final provider = context.read<UpdateProfileProvider>();
    final maskedPassword = await provider.getPasswordMasked();
    final actualPassword = await provider.getActualPassword();
    setState(() {
      _originalPassword = actualPassword;
      // Set the masked password to the password controller for display
      _passwordController.text = maskedPassword;
    });
  }

  @override
  void dispose() {
    _phoneController.removeListener(_onPhoneChanged);
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onPhoneChanged() {
    final provider = context.read<UpdateProfileProvider>();
    final originalPhone = provider.profileData?.email ??
        ''; // Use email as placeholder since no phone in API
    final currentPhone = _phoneController.text;

    if (currentPhone != originalPhone && !_isPhoneEdited) {
      setState(() {
        _isPhoneEdited = true;
      });
    } else if (currentPhone == originalPhone && _isPhoneEdited) {
      setState(() {
        _isPhoneEdited = false;
      });
    }
  }

  String? _validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'Nomor telepon tidak boleh kosong';
    }

    if (!RegExp(r'^08[0-9]{8,11}$').hasMatch(value)) {
      return 'Format nomor telepon tidak valid.\nHarus diawali 08 dan 10-13 digit';
    }

    return null;
  }

  Future<void> _updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isPhoneEdited) return;

    final provider = context.read<UpdateProfileProvider>();
    // Use the original password from storage for API call
    final success = await provider.updateUserProfile(
      _phoneController.text.trim(),
      _originalPassword, // Use original password, not from controller
    );

    if (mounted) {
      if (success) {
        setState(() {
          _isPhoneEdited = false;
        });

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text(provider.successMessage ?? 'Berhasil memperbarui profile'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 1),
          ),
        );

        // Wait a moment then redirect to login
        await Future.delayed(const Duration(seconds: 1));

        if (mounted) {
          // Navigate to login screen and clear all previous routes
          Navigator.of(context).pushNamedAndRemoveUntil(
            '/login',
            (route) => false,
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(provider.errorMessage ?? 'Gagal memperbarui profile'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Widget _buildTextFormField({
    required String label,
    String? value,
    bool isReadOnly = false,
    TextEditingController? controller,
    String? Function(String?)? validator,
    int maxLines = 1,
    bool obscureText = false,
    Widget? suffixIcon,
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
            color: isReadOnly
                ? AppTheme.lightGrey.withValues(alpha: 0.3)
                : AppTheme.lightGrey.withValues(alpha: 0.3),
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
            initialValue: controller == null ? value : null,
            readOnly: isReadOnly,
            validator: validator,
            maxLines: maxLines,
            obscureText: obscureText,
            style: TextStyle(
              fontSize: 14,
              color: isReadOnly
                  ? AppTheme.grey.withValues(alpha: 0.8)
                  : AppTheme.darkGrey,
            ),
            decoration: InputDecoration(
              hintText: isReadOnly ? null : 'Masukkan ${label.toLowerCase()}',
              hintStyle: TextStyle(
                color: AppTheme.grey.withValues(alpha: 0.7),
                fontSize: 14,
              ),
              suffixIcon: suffixIcon,
              border: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                borderSide: BorderSide.none,
              ),
              enabledBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: const BorderRadius.all(Radius.circular(16)),
                borderSide: BorderSide(
                  color: AppTheme.primaryRed.withValues(alpha: 0.5),
                  width: 2,
                ),
              ),
              errorBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                borderSide: BorderSide(
                  color: Colors.red,
                  width: 1,
                ),
              ),
              focusedErrorBorder: const OutlineInputBorder(
                borderRadius: BorderRadius.all(Radius.circular(16)),
                borderSide: BorderSide(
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
                // Header dengan back button dan title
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
                        // child: IconButton(
                        //   onPressed: () => Navigator.of(context).pop(),
                        //   icon: const Icon(Icons.arrow_back_rounded,
                        //       color: AppTheme.white),
                        // ),
                      ),
                      const Spacer(),
                      // Title
                      const Text(
                        'Update Profil',
                        style: TextStyle(
                          color: AppTheme.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(width: 48), // Balance space
                    ],
                  ),
                ),

                // Content area
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.only(top: 10),
                    decoration: const BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(32),
                        topRight: Radius.circular(32),
                      ),
                    ),
                    child: Consumer<UpdateProfileProvider>(
                      builder: (context, provider, child) {
                        if (provider.isLoading) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      AppTheme.primaryRed),
                                ),
                                SizedBox(height: 16),
                                Text(
                                  'Memuat data profile...',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppTheme.grey,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        if (provider.errorMessage != null &&
                            provider.profileData == null) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.error_outline,
                                    size: 64,
                                    color: Colors.red,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    provider.errorMessage!,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.red,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Container(
                                    decoration: BoxDecoration(
                                      gradient: AppTheme.primaryGradient,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () {
                                          provider.clearMessages();
                                          provider.fetchProfile();
                                        },
                                        borderRadius: BorderRadius.circular(12),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 24,
                                            vertical: 12,
                                          ),
                                          child: Text(
                                            'Coba Lagi',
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
                          );
                        }

                        final profileData = provider.profileData;
                        if (profileData == null) {
                          return const Center(
                            child: Text(
                              'Data profile tidak ditemukan',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppTheme.grey,
                              ),
                            ),
                          );
                        }

                        // Set phone number in controller if not already set (for demo, use email)
                        if (_phoneController.text.isEmpty &&
                            profileData.email != null) {
                          _phoneController.text =
                              '081234567890'; // Demo phone number since API doesn't provide it
                        }

                        return Form(
                          key: _formKey,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header info section
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        AppTheme.primaryRed
                                            .withValues(alpha: 0.1),
                                        AppTheme.primaryPink
                                            .withValues(alpha: 0.1),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppTheme.primaryRed
                                          .withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      // Logo wargaku dari assets
                                      Container(
                                        padding: const EdgeInsets.all(20),
                                        decoration: BoxDecoration(
                                          color: AppTheme.white
                                              .withValues(alpha: 0.15),
                                          borderRadius:
                                              BorderRadius.circular(28),
                                          border: Border.all(
                                            color: AppTheme.white
                                                .withValues(alpha: 0.3),
                                            width: 2,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppTheme.white
                                                  .withValues(alpha: 0.2),
                                              blurRadius: 20,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                        child: ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Image.asset(
                                            'assets/images/logo.png',
                                            width: 48,
                                            height: 48,
                                            fit: BoxFit.contain,
                                            errorBuilder:
                                                (context, error, stackTrace) {
                                              return const Icon(
                                                Icons.lock_outline_rounded,
                                                color: AppTheme.white,
                                                size: 48,
                                              );
                                            },
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      const Text(
                                        'UPDATE USER MEDIA CENTER',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.primaryRed,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'Perbarui informasi profil Anda',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppTheme.grey,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(height: 32),

                                // Form Fields - 2 Columns Layout
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Left Column
                                    Expanded(
                                      child: Column(
                                        children: [
                                          _buildTextFormField(
                                            label: 'Email',
                                            value: profileData.email ?? '-',
                                          ),
                                          const SizedBox(height: 20),
                                          _buildTextFormField(
                                            label: 'NIK',
                                            value: profileData.nik ?? '-',
                                          ),
                                          const SizedBox(height: 20),
                                          _buildTextFormField(
                                            label: 'Nama Lengkap',
                                            value: profileData.maskedName,
                                          ),
                                          const SizedBox(height: 20),
                                        ],
                                      ),
                                    ),

                                    const SizedBox(width: 16),

                                    // Right Column
                                    Expanded(
                                      child: Column(
                                        children: [
                                          _buildTextFormField(
                                            label: 'Provinsi',
                                            value: 'Jawa Timur',
                                          ),
                                          const SizedBox(height: 20),
                                          _buildTextFormField(
                                            label: 'Kota/Kabupaten',
                                            value: 'Kota Surabaya',
                                          ),
                                          const SizedBox(height: 20),
                                          _buildTextFormField(
                                            label: 'Kecamatan',
                                            value:
                                                profileData.kecamatanId?.name ??
                                                    '-',
                                          ),
                                          const SizedBox(height: 20),
                                          _buildTextFormField(
                                            label: 'Kelurahan',
                                            value:
                                                profileData.kelurahanId?.name ??
                                                    '-',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 20),

                                // Alamat - Full Width
                                _buildTextFormField(
                                  label: 'Alamat',
                                  value: profileData.maskedAddress,
                                  maxLines: 3,
                                ),

                                const SizedBox(height: 20),

                                // Nomor Telepon - Full Width (Editable)
                                _buildTextFormField(
                                  label: 'Nomor Telepon *',
                                  value: '',
                                  isReadOnly: false,
                                  controller: _phoneController,
                                  validator: _validatePhoneNumber,
                                ),

                                const SizedBox(height: 20),

                                // Password Section - 2 Columns
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _buildTextFormField(
                                        label: 'Password',
                                        controller: _passwordController,
                                        obscureText: !_isPasswordVisible,
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _isPasswordVisible
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                            color: AppTheme.grey,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _isPasswordVisible =
                                                  !_isPasswordVisible;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildTextFormField(
                                        label: 'Konfirmasi Password',
                                        controller: _confirmPasswordController,
                                        obscureText: !_isConfirmPasswordVisible,
                                        suffixIcon: IconButton(
                                          icon: Icon(
                                            _isConfirmPasswordVisible
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                            color: AppTheme.grey,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              _isConfirmPasswordVisible =
                                                  !_isConfirmPasswordVisible;
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                // Info text
                                Text(
                                  '* Hanya nomor telepon yang dapat diubah',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),

                                const SizedBox(height: 16),

                                // Disclaimer
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.blue[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.blue[200]!,
                                    ),
                                  ),
                                  child: RichText(
                                    text: const TextSpan(
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black87,
                                      ),
                                      children: [
                                        TextSpan(
                                          text: 'Dengan Klik Tombol "',
                                        ),
                                        TextSpan(
                                          text: 'UPDATE',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.primaryRed,
                                          ),
                                        ),
                                        TextSpan(
                                          text:
                                              '", Anda Setuju Dengan Kebijakan Privasi Tentang Penggunaan Wargaku',
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 32),

                                // Update Button
                                SizedBox(
                                  width: double.infinity,
                                  height: 48,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient:
                                          provider.isUpdating || !_isPhoneEdited
                                              ? LinearGradient(
                                                  colors: [
                                                    Colors.grey[300]!,
                                                    Colors.grey[400]!,
                                                  ],
                                                )
                                              : AppTheme.primaryGradient,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: provider.isUpdating ||
                                                !_isPhoneEdited
                                            ? null
                                            : _updateProfile,
                                        borderRadius: BorderRadius.circular(12),
                                        child: Center(
                                          child: provider.isUpdating
                                              ? const Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  children: [
                                                    SizedBox(
                                                      width: 20,
                                                      height: 20,
                                                      child:
                                                          CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        valueColor:
                                                            AlwaysStoppedAnimation<
                                                                    Color>(
                                                                Colors.white),
                                                      ),
                                                    ),
                                                    SizedBox(width: 12),
                                                    Text(
                                                      'Memperbarui...',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : Text(
                                                  _isPhoneEdited
                                                      ? 'Update'
                                                      : 'Tidak Ada Perubahan',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                    color:
                                                        provider.isUpdating ||
                                                                !_isPhoneEdited
                                                            ? Colors.grey[600]
                                                            : Colors.white,
                                                  ),
                                                ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 24),
                                Container(
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightGrey
                                        .withValues(alpha: 0.3),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppTheme.primaryRed
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: _goBackToLogin,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: const Center(
                                          child: Text(
                                            'Kembali ke Login',
                                            style: TextStyle(
                                              color: AppTheme.primaryRed,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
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
