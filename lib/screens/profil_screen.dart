import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_widget.dart';
import '../widgets/app_header.dart';
import 'login_screen.dart';
import 'detail_profil_screen.dart';
import 'riwayat_pengaduan_screen.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              const AppHeader(
                title: 'Profil Saya',
                subtitle: 'Kelola informasi pribadi Anda',
                showBookmark: true,
              ),

              // Content
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: AppTheme.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: Consumer<AuthProvider>(
                    builder: (context, authProvider, child) {
                      if (authProvider.isLoading) {
                        return const LoadingWidget(
                          message: 'Memuat profil...',
                        );
                      }

                      if (!authProvider.isLoggedIn ||
                          authProvider.user == null) {
                        return _buildGuestView(context);
                      }

                      return _buildUserProfile(context, authProvider);

                      // return _buildUserProfile(context, authProvider;
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuestView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_outline,
                size: 60,
                color: AppTheme.white,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Belum Login',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Silakan login untuk mengakses fitur profil dan layanan lainnya',
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryRed,
                  foregroundColor: AppTheme.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Login Sekarang',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            _buildGuestMenuItems(context),
          ],
        ),
      ),
    );
  }

  Widget _buildUserProfile(BuildContext context, AuthProvider authProvider) {
    final user =
        authProvider.user!; // Sekarang aman karena kita tahu user sudah login

    return RefreshIndicator(
      onRefresh: () async {
        await authProvider.fetchUserProfile();
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            // User Info Card
            _buildUserInfoCard(user),
            const SizedBox(height: 24),

            // Menu Items
            _buildMenuItems(context, authProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfoCard(dynamic user) {
    final username = user.username ?? '-';
    final name = user.nama ?? user.name ?? '';
    final email = user.email ?? '';
    final phone = user.nomorTelepon ?? user.noTelp ?? user.phone ?? '';
    // NIK diganti username jika kosong
    final nik = user.nik ?? username;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryRed.withValues(alpha: 0.3),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Profile Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppTheme.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              size: 40,
              color: AppTheme.white,
            ),
          ),
          const SizedBox(height: 20),

          // Name
          Text(
            name.isNotEmpty ? name : username,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppTheme.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),

          // User Details with Icons and Labels
          _buildUserDetailRow(
              Icons.email, 'Email', email.isNotEmpty ? email : '-'),
          const SizedBox(height: 16),
          _buildUserDetailRow(
              Icons.phone, 'No. Telepon', phone.isNotEmpty ? phone : '-'),
          const SizedBox(height: 16),
          _buildUserDetailRow(
              Icons.credit_card, 'NIK', nik.isNotEmpty ? nik : '-'),
        ],
      ),
    );
  }

  Widget _buildUserDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 20,
          color: AppTheme.white.withValues(alpha: 0.9),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: AppTheme.white.withValues(alpha: 0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Widget _buildUserInfoCard(dynamic user) {
  //   // Sesuaikan dengan property UserModel Anda
  //   final name = user.nama ?? user.name ?? 'User';
  //   final email = user.email ?? '';
  //   final phone = user.nomorTelepon ?? user.noTelp ?? user.phone ?? '';
  //   final nik = user.nik ?? '';

  //   return Container(
  //     width: double.infinity,
  //     padding: const EdgeInsets.all(20),
  //     decoration: BoxDecoration(
  //       gradient: AppTheme.primaryGradient,
  //       borderRadius: BorderRadius.circular(16),
  //       boxShadow: [
  //         BoxShadow(
  //           color: AppTheme.primaryRed.withValues(alpha: 0.3),
  //           blurRadius: 15,
  //           offset: const Offset(0, 5),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       children: [
  //         Container(
  //           width: 80,
  //           height: 80,
  //           decoration: BoxDecoration(
  //             color: AppTheme.white.withValues(alpha: 0.2),
  //             shape: BoxShape.circle,
  //           ),
  //           child: const Icon(
  //             Icons.person,
  //             size: 40,
  //             color: AppTheme.white,
  //           ),
  //         ),
  //         const SizedBox(height: 16),
  //         Text(
  //           name,
  //           style: const TextStyle(
  //             fontSize: 20,
  //             fontWeight: FontWeight.bold,
  //             color: AppTheme.white,
  //           ),
  //         ),
  //         if (email.isNotEmpty) ...[
  //           const SizedBox(height: 4),
  //           Text(
  //             email,
  //             style: const TextStyle(
  //               fontSize: 14,
  //               color: AppTheme.white,
  //             ),
  //           ),
  //         ],
  //         if (phone.isNotEmpty) ...[
  //           const SizedBox(height: 4),
  //           Text(
  //             phone,
  //             style: const TextStyle(
  //               fontSize: 14,
  //               color: AppTheme.white,
  //             ),
  //           ),
  //         ],
  //         if (nik.isNotEmpty) ...[
  //           const SizedBox(height: 4),
  //           Text(
  //             'NIK: $nik',
  //             style: const TextStyle(
  //               fontSize: 12,
  //               color: AppTheme.white,
  //             ),
  //           ),
  //         ],
  //       ],
  //     ),
  //   );
  // }

  Widget _buildGuestMenuItems(BuildContext context) {
    final guestMenuItems = [
      {
        'icon': Icons.info_outline,
        'title': 'Tentang Aplikasi',
        'subtitle': 'Informasi tentang WarGaku',
        'onTap': () => _showAboutDialog(context),
      },
      {
        'icon': Icons.help_outline,
        'title': 'Bantuan',
        'subtitle': 'Panduan penggunaan aplikasi',
        'onTap': () => _showHelpDialog(context),
      },
      {
        'icon': Icons.privacy_tip_outlined,
        'title': 'Kebijakan Privasi',
        'subtitle': 'Kebijakan dan ketentuan',
        'onTap': () => _showPrivacyDialog(context),
      },
    ];

    return Column(
      children: [
        for (final item in guestMenuItems)
          _buildMenuItem(
            icon: item['icon'] as IconData,
            title: item['title'] as String,
            subtitle: item['subtitle'] as String,
            onTap: item['onTap'] as VoidCallback,
            showArrow: true,
          ),
      ],
    );
  }

  Widget _buildMenuItems(BuildContext context, AuthProvider authProvider) {
    final menuItems = [
      {
        'icon': Icons.edit_outlined,
        'title': 'Lihat Profil',
        'subtitle': 'Ubah informasi pribadi',
        'onTap': () => _editProfile(context, authProvider),
      },
      {
        'icon': Icons.report_outlined,
        'title': 'Riwayat Pengaduan',
        'subtitle': 'Lihat pengaduan yang pernah dibuat',
        'onTap': () => _viewComplaintHistory(context),
      },
      {
        'icon': Icons.notifications_outlined,
        'title': 'Notifikasi',
        'subtitle': 'Pengaturan notifikasi',
        'onTap': () => _notificationSettings(context),
      },
      {
        'icon': Icons.security_outlined,
        'title': 'Keamanan',
        'subtitle': 'Ubah password dan keamanan',
        'onTap': () => _securitySettings(context),
      },
      {
        'icon': Icons.info_outline,
        'title': 'Tentang Aplikasi',
        'subtitle': 'Informasi tentang WarGaku',
        'onTap': () => _showAboutDialog(context),
      },
      {
        'icon': Icons.help_outline,
        'title': 'Bantuan',
        'subtitle': 'Panduan penggunaan aplikasi',
        'onTap': () => _showHelpDialog(context),
      },
      {
        'icon': Icons.privacy_tip_outlined,
        'title': 'Kebijakan Privasi',
        'subtitle': 'Kebijakan dan ketentuan',
        'onTap': () => _showPrivacyDialog(context),
      },
    ];

    return Column(
      children: [
        for (final item in menuItems)
          _buildMenuItem(
            icon: item['icon'] as IconData,
            title: item['title'] as String,
            subtitle: item['subtitle'] as String,
            onTap: item['onTap'] as VoidCallback,
            showArrow: true,
          ),
        const SizedBox(height: 20),
        _buildMenuItem(
          icon: Icons.logout,
          title: 'Logout',
          subtitle: 'Keluar dari aplikasi',
          onTap: () => _logout(context, authProvider),
          showArrow: false,
          isDanger: true,
        ),
      ],
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool showArrow = true,
    bool isDanger = false,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
            border: Border.all(
              color: AppTheme.lightGrey,
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isDanger
                      ? Colors.red.withValues(alpha: 0.1)
                      : AppTheme.primaryRed.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: isDanger ? Colors.red : AppTheme.primaryRed,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDanger ? Colors.red : AppTheme.darkGrey,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppTheme.grey,
                      ),
                    ),
                  ],
                ),
              ),
              if (showArrow)
                const Icon(
                  Icons.arrow_forward_ios,
                  color: AppTheme.grey,
                  size: 16,
                ),
            ],
          ),
        ),
      ),
    );
  }

  // Action methods
  void _editProfile(BuildContext context, AuthProvider authProvider) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const DetailProfilScreen(),
      ),
    );
  }

  void _viewComplaintHistory(BuildContext context) {
    // Import the screen directly to avoid constructor issues
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const RiwayatPengaduanScreen(),
      ),
    );
  }

  void _notificationSettings(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur pengaturan notifikasi akan segera hadir'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _securitySettings(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Fitur pengaturan keamanan akan segera hadir'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _logout(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await authProvider.logout();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Berhasil logout'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
            child: const Text(
              'Logout',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tentang WarGaku'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'WarGaku - Aplikasi Warga Surabaya',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text('Versi: 1.0.0'),
            SizedBox(height: 8),
            Text(
              'Aplikasi resmi untuk warga Kota Surabaya yang menyediakan berbagai layanan digital dan informasi pemerintahan.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bantuan'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cara menggunakan WarGaku:',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 8),
            Text('1. Login dengan akun Anda'),
            Text('2. Pilih layanan yang dibutuhkan'),
            Text('3. Isi formulir dengan lengkap'),
            Text('4. Tunggu proses dari pihak terkait'),
            SizedBox(height: 8),
            Text(
              'Untuk bantuan lebih lanjut, hubungi customer service melalui menu kontak.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showPrivacyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kebijakan Privasi'),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kebijakan Privasi WarGaku',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Kami berkomitmen melindungi privasi dan keamanan data pribadi Anda. Data yang dikumpulkan hanya digunakan untuk keperluan layanan pemerintahan dan tidak akan dibagikan kepada pihak ketiga tanpa persetujuan Anda.',
              ),
              SizedBox(height: 8),
              Text(
                'Dengan menggunakan aplikasi ini, Anda menyetujui pengumpulan dan penggunaan data sesuai dengan kebijakan privasi yang berlaku.',
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}
