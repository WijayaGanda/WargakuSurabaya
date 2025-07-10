import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../screens/main_screen.dart';
import '../providers/admin_auth_provider.dart';
import '../providers/pengaduan_admin_provider.dart';
import '../models/pengaduan_admin_model.dart';
import '../widgets/admin_navigation_wrapper.dart';
import '../../widgets/app_header.dart';
import 'admin_detail_pengaduan_screen.dart';
import 'admin_statistik_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  String _currentPage = 'dashboard';
  bool _hasRedirected = false;

  final Map<String, Widget> _screens = {
    'dashboard': const AdminDashboardWidget(),
    'profil': const AdminProfilScreen(),
  };

  final Map<String, String> _titles = {
    'dashboard': 'Panel Admin',
    'profil': 'Profil Admin',
  };

  final Map<String, String> _subtitles = {
    'dashboard': 'Kelola sistem Wargaku',
    'profil': 'Kelola profil dan pengaturan admin',
  };

  void _onPageChanged(String page) {
    setState(() {
      _currentPage = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<AdminAuthProvider, AuthProvider>(
      builder: (context, adminAuthProvider, authProvider, child) {
        // Check if admin is logged in (either dummy admin atau OPD user)
        final bool isAdminLoggedIn = adminAuthProvider.isLoggedIn ||
            (authProvider.isLoggedIn && authProvider.isAdmin());

        if (!isAdminLoggedIn) {
          // Redirect ke MainScreen langsung tanpa loop
          if (!_hasRedirected) {
            debugPrint(
                '⚠️ Admin not logged in, redirecting to MainScreen directly');
            _hasRedirected = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => const MainScreen()),
                );
              }
            });
          }
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
              ),
            ),
          );
        }

        return AdminNavigationWrapper(
          initialPage: _currentPage,
          currentPage: _currentPage,
          onPageChanged: _onPageChanged,
          child: Column(
            children: [
              // App Header
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppTheme.primaryRed, AppTheme.primaryPink],
                  ),
                ),
                child: AppHeader(
                  title: _titles[_currentPage] ?? 'Admin Panel',
                  subtitle: _subtitles[_currentPage] ??
                      'Kelola sistem Wargaku dengan mudah',
                  showBookmark: false, // Admin tidak perlu bookmark
                ),
              ),
              // Content
              Expanded(
                child: _screens[_currentPage] ?? const AdminDashboardWidget(),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Create a simple profile screen for admin
class AdminProfilScreen extends StatelessWidget {
  const AdminProfilScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<AdminAuthProvider, AuthProvider>(
      builder: (context, adminAuthProvider, authProvider, child) {
        // Tentukan data user yang akan ditampilkan
        String userName;
        String userEmail;
        String userPhone;
        String userNik;

        if (adminAuthProvider.isLoggedIn) {
          // Dummy admin data
          final adminUser = adminAuthProvider.adminUser;
          userName = adminUser?.nama ?? 'Administrator';
          userEmail = adminUser?.email ?? 'admin@wargaku.com';
          userPhone = adminUser?.nomorTelepon ?? '08123456789';
          userNik = adminUser?.nik ?? '1234567890123456';
        } else if (authProvider.isLoggedIn && authProvider.isAdmin()) {
          // OPD user data from API
          final user = authProvider.user;
          userName = user?.nama ?? 'OPD Admin';
          userEmail = user?.email ?? 'opd@wargaku.com';
          userPhone = user?.nomorTelepon ?? '-';
          userNik = user?.nik ?? '-';
        } else {
          // Fallback
          userName = 'Administrator';
          userEmail = 'admin@wargaku.com';
          userPhone = '08123456789';
          userNik = '1234567890123456';
        }

        return Scaffold(
          backgroundColor: AppTheme.lightGrey,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Card with gradient background
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppTheme.primaryRed, AppTheme.primaryPink],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 40,
                        backgroundColor: AppTheme.white,
                        child: Icon(
                          Icons.person,
                          size: 40,
                          color: AppTheme.primaryRed,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        userName,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.white,
                        ),
                      ),
                      const SizedBox(height: 20),
                      // Email
                      Row(
                        children: [
                          const Icon(Icons.email,
                              color: AppTheme.white, size: 20),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Email',
                                style: TextStyle(
                                  color: AppTheme.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                userEmail,
                                style: const TextStyle(
                                  color: AppTheme.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Phone
                      Row(
                        children: [
                          const Icon(Icons.phone,
                              color: AppTheme.white, size: 20),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'No. Telepon',
                                style: TextStyle(
                                  color: AppTheme.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                userPhone,
                                style: const TextStyle(
                                  color: AppTheme.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // NIK
                      Row(
                        children: [
                          const Icon(Icons.credit_card,
                              color: AppTheme.white, size: 20),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'NIK',
                                style: TextStyle(
                                  color: AppTheme.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                userNik,
                                style: const TextStyle(
                                  color: AppTheme.white,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Menu Items
                _buildMenuCard(
                  icon: Icons.edit,
                  title: 'Lihat Profil',
                  subtitle: 'Ubah informasi pribadi',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Fitur edit profil dalam pengembangan'),
                        backgroundColor: AppTheme.primaryRed,
                      ),
                    );
                  },
                ),

                _buildMenuCard(
                  icon: Icons.history,
                  title: 'Riwayat Pengaduan',
                  subtitle: 'Lihat pengaduan yang pernah dibuat',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Membuka riwayat pengaduan'),
                        backgroundColor: AppTheme.primaryRed,
                      ),
                    );
                  },
                ),

                _buildMenuCard(
                  icon: Icons.notifications,
                  title: 'Notifikasi',
                  subtitle: 'Pengaturan notifikasi',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Membuka pengaturan notifikasi'),
                        backgroundColor: AppTheme.primaryRed,
                      ),
                    );
                  },
                ),

                _buildMenuCard(
                  icon: Icons.security,
                  title: 'Keamanan',
                  subtitle: 'Ubah password dan keamanan',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Membuka pengaturan keamanan'),
                        backgroundColor: AppTheme.primaryRed,
                      ),
                    );
                  },
                ),

                _buildMenuCard(
                  icon: Icons.info,
                  title: 'Tentang Aplikasi',
                  subtitle: 'Informasi tentang Wargaku',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Membuka tentang aplikasi'),
                        backgroundColor: AppTheme.primaryRed,
                      ),
                    );
                  },
                ),

                _buildMenuCard(
                  icon: Icons.help,
                  title: 'Bantuan',
                  subtitle: 'Panduan penggunaan aplikasi',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Membuka bantuan'),
                        backgroundColor: AppTheme.primaryRed,
                      ),
                    );
                  },
                ),

                _buildMenuCard(
                  icon: Icons.privacy_tip,
                  title: 'Kebijakan Privasi',
                  subtitle: 'Kebijakan dan ketentuan',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Membuka kebijakan privasi'),
                        backgroundColor: AppTheme.primaryRed,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // Logout Button
                _buildMenuCard(
                  icon: Icons.logout,
                  title: 'Logout',
                  subtitle: 'Keluar dari aplikasi',
                  onTap: () => _showLogoutDialog(context),
                  isDestructive: true,
                ),

                const SizedBox(
                    height: 100), // Extra space for bottom navigation
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDestructive
                ? Colors.red.withValues(alpha: 0.1)
                : AppTheme.primaryRed.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            color: isDestructive ? Colors.red : AppTheme.primaryRed,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDestructive ? Colors.red : AppTheme.darkGrey,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: const TextStyle(
            color: AppTheme.grey,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios,
          size: 16,
          color: AppTheme.grey,
        ),
        onTap: onTap,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content:
              const Text('Apakah Anda yakin ingin keluar dari panel admin?'),
          actions: [
            TextButton(
              child: const Text('Batal'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Keluar'),
              onPressed: () async {
                Navigator.of(context).pop();

                try {
                  final adminAuthProvider = context.read<AdminAuthProvider>();
                  final authProvider = context.read<AuthProvider>();

                  debugPrint('🚪 Starting logout process...');

                  // Logout dari semua provider untuk memastikan state bersih
                  await Future.wait([
                    adminAuthProvider.logoutAdmin(),
                    authProvider.logout(),
                  ]);

                  debugPrint('✅ All providers logged out');

                  if (context.mounted) {
                    // Gunakan pushNamedAndRemoveUntil untuk reset navigation stack
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/',
                      (route) => false,
                    );
                  }
                } catch (e) {
                  debugPrint('❌ Logout error: $e');
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Gagal logout: $e'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
            ),
          ],
        );
      },
    );
  }
}

// Create dashboard widget for admin interface
class AdminDashboardWidget extends StatefulWidget {
  const AdminDashboardWidget({super.key});

  @override
  State<AdminDashboardWidget> createState() => _AdminDashboardWidgetState();
}

class _AdminDashboardWidgetState extends State<AdminDashboardWidget> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    if (mounted) {
      final provider = context.read<PengaduanAdminProvider>();
      await provider.fetchPengaduan();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<PengaduanAdminProvider>(
      builder: (context, provider, child) {
        final totalPengaduan = provider.pengaduanList.length;
        final pengaduanBaru =
            provider.pengaduanList.where((p) => p.status == 'Pending').length;
        final pengaduanProses =
            provider.pengaduanList.where((p) => p.status == 'Proses').length;
        final pengaduanSelesai =
            provider.pengaduanList.where((p) => p.status == 'Selesai').length;

        return Scaffold(
          backgroundColor: AppTheme.lightGrey,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Statistics Cards
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        title: 'Total Pengaduan',
                        value: totalPengaduan.toString(),
                        icon: Icons.report_problem,
                        color: AppTheme.primaryRed,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AdminStatistikScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        title: 'Pengaduan Baru',
                        value: pengaduanBaru.toString(),
                        icon: Icons.fiber_new,
                        color: Colors.orange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AdminStatistikScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        title: 'Sedang Proses',
                        value: pengaduanProses.toString(),
                        icon: Icons.pending,
                        color: Colors.blue,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AdminStatistikScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        title: 'Selesai',
                        value: pengaduanSelesai.toString(),
                        icon: Icons.check_circle,
                        color: Colors.green,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const AdminStatistikScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Quick Actions
                const Text(
                  'Aksi Cepat',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        title: 'Kelola Pengaduan',
                        icon: Icons.assignment,
                        color: AppTheme.primaryRed,
                        onTap: () {
                          // Navigate to manage complaints
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Navigasi ke halaman kelola pengaduan'),
                              backgroundColor: AppTheme.primaryRed,
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildActionButton(
                        title: 'Lihat Statistik',
                        icon: Icons.analytics,
                        color: Colors.blue,
                        onTap: () {
                          // Navigate to statistics
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Navigasi ke halaman statistik'),
                              backgroundColor: Colors.blue,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Recent Complaints
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pengaduan Terbaru',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        // Navigate to all complaints
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Navigasi ke semua pengaduan'),
                            backgroundColor: AppTheme.primaryRed,
                          ),
                        );
                      },
                      child: const Text('Lihat Semua'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Show loading or complaints list
                if (provider.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
                      ),
                    ),
                  )
                else if (provider.pengaduanList.isEmpty)
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.all(40),
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 48,
                            color: AppTheme.grey,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Belum ada pengaduan',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.grey,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Pengaduan warga akan muncul di sini',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  // Complaints List
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: provider.pengaduanList.length > 5
                        ? 5
                        : provider.pengaduanList.length,
                    itemBuilder: (context, index) {
                      final pengaduan = provider.pengaduanList[index];
                      return _buildPengaduanCard(pengaduan);
                    },
                  ),

                const SizedBox(
                    height: 100), // Extra space for bottom navigation
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: 0.1),
                color.withValues(alpha: 0.05)
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(icon, color: color, size: 24),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.darkGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: color,
          ),
          child: Column(
            children: [
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPengaduanCard(PengaduanAdminModel pengaduan) {
    Color statusColor;
    switch (pengaduan.status.toLowerCase()) {
      case 'menunggu':
        statusColor = Colors.orange;
        break;
      case 'proses':
        statusColor = Colors.blue;
        break;
      case 'selesai':
        statusColor = Colors.green;
        break;
      default:
        statusColor = AppTheme.grey;
    }

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AdminDetailPengaduanScreen(
                pengaduan: pengaduan,
              ),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      pengaduan.status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryRed.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      pengaduan.kategori,
                      style: const TextStyle(
                        color: AppTheme.primaryRed,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                pengaduan.judul,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkGrey,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                pengaduan.deskripsi,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.grey,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, size: 16, color: AppTheme.grey),
                      const SizedBox(width: 4),
                      Text(
                        pengaduan.namaWarga,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.grey,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 16, color: AppTheme.grey),
                      const SizedBox(width: 4),
                      Text(
                        pengaduan.tanggalPengaduan.toString().split(' ')[0],
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
