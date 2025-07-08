import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../widgets/admin_header.dart';
import '../widgets/admin_pengaduan_card.dart';
import '../providers/pengaduan_admin_provider.dart';
import 'admin_detail_pengaduan_screen.dart';

class AdminRiwayatPengaduanScreen extends StatefulWidget {
  final String? initialStatus;

  const AdminRiwayatPengaduanScreen({
    super.key,
    this.initialStatus,
  });

  @override
  State<AdminRiwayatPengaduanScreen> createState() => _AdminRiwayatPengaduanScreenState();
}

class _AdminRiwayatPengaduanScreenState extends State<AdminRiwayatPengaduanScreen> {
  String selectedStatus = 'all';
  List<String> statusOptions = ['all', 'pending', 'proses', 'selesai', 'ditolak'];

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.initialStatus ?? 'all';
    _loadData();
  }

  Future<void> _loadData() async {
    final provider = context.read<PengaduanAdminProvider>();
    await provider.fetchPengaduan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      body: Column(
        children: [
          AdminHeader(
            title: 'Riwayat Pengaduan',
            subtitle: 'Kelola pengaduan warga',
            leadingIcon: Icons.arrow_back,
            onLeadingPressed: () => Navigator.pop(context),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: AppTheme.white),
                onPressed: _loadData,
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: statusOptions.map((status) {
                  final isSelected = selectedStatus == status;
                  return Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(
                        status == 'all' ? 'Semua' : status.toUpperCase(),
                        style: TextStyle(
                          color: isSelected ? AppTheme.white : AppTheme.darkGrey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          selectedStatus = status;
                        });
                      },
                      backgroundColor: AppTheme.white,
                      selectedColor: AppTheme.primaryRed,
                      elevation: 2,
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          Expanded(
            child: Consumer<PengaduanAdminProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.primaryRed,
                    ),
                  );
                }

                if (provider.errorMessage != null) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: AppTheme.grey,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          provider.errorMessage!,
                          style: const TextStyle(
                            fontSize: 16,
                            color: AppTheme.darkGrey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadData,
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  );
                }

                final pengaduanList = selectedStatus == 'all'
                    ? provider.pengaduanList
                    : provider.getPengaduanByStatus(selectedStatus);

                if (pengaduanList.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.inbox_outlined,
                          size: 64,
                          color: AppTheme.grey,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Tidak ada pengaduan',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.darkGrey,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: pengaduanList.length,
                  itemBuilder: (context, index) {
                    final pengaduan = pengaduanList[index];
                    return AdminPengaduanCard(
                      pengaduan: pengaduan,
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
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
