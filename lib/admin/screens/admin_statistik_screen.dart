import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../providers/pengaduan_admin_provider.dart';

class AdminStatistikScreen extends StatefulWidget {
  const AdminStatistikScreen({super.key});

  @override
  State<AdminStatistikScreen> createState() => _AdminStatistikScreenState();
}

class _AdminStatistikScreenState extends State<AdminStatistikScreen> {
  @override
  void initState() {
    super.initState();
    // Menunda pemanggilan _loadData() sampai setelah frame pertama selesai dibangun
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
    return Container(
      color: AppTheme.lightGrey,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(MediaQuery.of(context).size.width * 0.04),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer<PengaduanAdminProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryRed,
                    ),
                  );
                }

                final pengaduanList = provider.pengaduanList;
                final totalPengaduan = pengaduanList.length;
                final pengaduanBaru =
                    pengaduanList.where((p) => p.status == 'Menunggu').length;
                final pengaduanProses =
                    pengaduanList.where((p) => p.status == 'Diproses').length;
                final pengaduanSelesai =
                    pengaduanList.where((p) => p.status == 'Selesai').length;
                final pengaduanDitolak =
                    pengaduanList.where((p) => p.status == 'Ditolak').length;

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Statistik Pengaduan',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkGrey,
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Total Pengaduan
                      AdminStatsCard(
                        title: 'Total Pengaduan',
                        count: totalPengaduan.toString(),
                        icon: Icons.report_problem,
                        color: AppTheme.primaryRed,
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),

                      // Status Cards
                      Row(
                        children: [
                          Expanded(
                            child: AdminStatsCard(
                              title: 'Menunggu',
                              count: pengaduanBaru.toString(),
                              icon: Icons.pending,
                              color: Colors.orange,
                              onTap: () {},
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AdminStatsCard(
                              title: 'Diproses',
                              count: pengaduanProses.toString(),
                              icon: Icons.work,
                              color: Colors.blue,
                              onTap: () {},
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      Row(
                        children: [
                          Expanded(
                            child: AdminStatsCard(
                              title: 'Selesai',
                              count: pengaduanSelesai.toString(),
                              icon: Icons.check_circle,
                              color: Colors.green,
                              onTap: () {},
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: AdminStatsCard(
                              title: 'Ditolak',
                              count: pengaduanDitolak.toString(),
                              icon: Icons.cancel,
                              color: Colors.red,
                              onTap: () {},
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // Grafik Persentase
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Persentase Status',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.darkGrey,
                              ),
                            ),
                            const SizedBox(height: 16),
                            if (totalPengaduan > 0) ...[
                              _buildPercentageBar(
                                'Menunggu',
                                pengaduanBaru,
                                totalPengaduan,
                                Colors.orange,
                              ),
                              const SizedBox(height: 8),
                              _buildPercentageBar(
                                'Diproses',
                                pengaduanProses,
                                totalPengaduan,
                                Colors.blue,
                              ),
                              const SizedBox(height: 8),
                              _buildPercentageBar(
                                'Selesai',
                                pengaduanSelesai,
                                totalPengaduan,
                                Colors.green,
                              ),
                              const SizedBox(height: 8),
                              _buildPercentageBar(
                                'Ditolak',
                                pengaduanDitolak,
                                totalPengaduan,
                                Colors.red,
                              ),
                            ] else
                              const Center(
                                child: Text(
                                  'Belum ada data pengaduan',
                                  style: TextStyle(
                                    color: AppTheme.grey,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPercentageBar(String label, int count, int total, Color color) {
    final percentage = total > 0 ? (count / total * 100) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.darkGrey,
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Container(
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            color: AppTheme.lightGrey,
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: percentage / 100,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: color,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// AdminStatsCard widget - consolidated into this file
class AdminStatsCard extends StatelessWidget {
  final String title;
  final String count;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const AdminStatsCard({
    super.key,
    required this.title,
    required this.count,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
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
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 40,
                color: color,
              ),
              const SizedBox(height: 12),
              Text(
                count,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppTheme.darkGrey,
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
