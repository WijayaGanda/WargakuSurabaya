import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/user_activity_detector.dart';
import '../widgets/admin_header.dart';
import '../widgets/admin_stats_card.dart';
import '../providers/pengaduan_admin_provider.dart';
import '../providers/admin_auth_provider.dart';
import 'admin_riwayat_pengaduan_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<PengaduanAdminProvider>();
    await provider.fetchPengaduan();
  }

  @override
  Widget build(BuildContext context) {
    return UserActivityDetector(
      child: Scaffold(
        backgroundColor: AppTheme.lightGrey,
        body: Column(
          children: [
            AdminHeader(
              title: 'Dashboard Admin',
              subtitle: 'Kelola pengaduan warga',
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: AppTheme.white),
                  onPressed: _loadData,
                ),
              ],
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Statistik Pengaduan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Consumer<PengaduanAdminProvider>(
                      builder: (context, provider, child) {
                        if (provider.isLoading) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryRed,
                            ),
                          );
                        }

                        final totalPengaduan = provider.pengaduanList.length;
                        final pendingPengaduan =
                            provider.getPengaduanByStatus('pending').length;
                        final prosesPengaduan =
                            provider.getPengaduanByStatus('proses').length;
                        final selesaiPengaduan =
                            provider.getPengaduanByStatus('selesai').length;

                        return GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 16,
                          childAspectRatio: 1.2,
                          children: [
                            AdminStatsCard(
                              title: 'Total Pengaduan',
                              count: totalPengaduan.toString(),
                              icon: Icons.report,
                              color: AppTheme.primaryRed,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AdminRiwayatPengaduanScreen(),
                                  ),
                                );
                              },
                            ),
                            AdminStatsCard(
                              title: 'Pending',
                              count: pendingPengaduan.toString(),
                              icon: Icons.pending_actions,
                              color: Colors.orange,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AdminRiwayatPengaduanScreen(
                                      initialStatus: 'pending',
                                    ),
                                  ),
                                );
                              },
                            ),
                            AdminStatsCard(
                              title: 'Diproses',
                              count: prosesPengaduan.toString(),
                              icon: Icons.build,
                              color: Colors.blue,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AdminRiwayatPengaduanScreen(
                                      initialStatus: 'proses',
                                    ),
                                  ),
                                );
                              },
                            ),
                            AdminStatsCard(
                              title: 'Selesai',
                              count: selesaiPengaduan.toString(),
                              icon: Icons.check_circle,
                              color: Colors.green,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AdminRiwayatPengaduanScreen(
                                      initialStatus: 'selesai',
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Menu Utama',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkGrey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CustomButton(
                      text: 'Lihat Semua Pengaduan',
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const AdminRiwayatPengaduanScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    CustomButton(
                      text: 'Logout',
                      onPressed: () async {
                        final adminAuthProvider =
                            context.read<AdminAuthProvider>();
                        await adminAuthProvider.logoutAdmin();

                        // Check if context is still mounted before navigation
                        if (context.mounted) {
                          Navigator.of(context).pushReplacementNamed('/');
                        }
                      },
                      isOutlined: true,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
