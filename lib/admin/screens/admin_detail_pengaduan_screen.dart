import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/app_theme.dart';
import '../../widgets/custom_button.dart';
import '../widgets/admin_header.dart';
import '../models/pengaduan_admin_model.dart';
import '../providers/pengaduan_admin_provider.dart';

class AdminDetailPengaduanScreen extends StatefulWidget {
  final PengaduanAdminModel pengaduan;

  const AdminDetailPengaduanScreen({
    super.key,
    required this.pengaduan,
  });

  @override
  State<AdminDetailPengaduanScreen> createState() => _AdminDetailPengaduanScreenState();
}

class _AdminDetailPengaduanScreenState extends State<AdminDetailPengaduanScreen> {
  final TextEditingController _catatanController = TextEditingController();
  String selectedStatus = 'proses';

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.pengaduan.status;
    _catatanController.text = widget.pengaduan.catatan ?? '';
  }

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  Future<void> _updateStatus() async {
    final provider = context.read<PengaduanAdminProvider>();
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(
          color: AppTheme.primaryRed,
        ),
      ),
    );

    try {
      await provider.updateStatusPengaduan(
        widget.pengaduan.id,
        selectedStatus,
        _catatanController.text,
      );
      
      // Check if widget is still mounted before navigation
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog
      Navigator.pop(context); // Go back to previous screen
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status pengaduan berhasil diperbarui'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      // Check if widget is still mounted before navigation
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memperbarui status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getStatusColor() {
    switch (selectedStatus.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'proses':
        return Colors.blue;
      case 'selesai':
        return Colors.green;
      case 'ditolak':
        return Colors.red;
      default:
        return AppTheme.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGrey,
      body: Column(
        children: [
          AdminHeader(
            title: 'Detail Pengaduan',
            subtitle: 'Kelola status pengaduan',
            leadingIcon: Icons.arrow_back,
            onLeadingPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.pengaduan.judul,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkGrey,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  widget.pengaduan.status,
                                  style: const TextStyle(
                                    color: AppTheme.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _buildInfoRow('Kategori', widget.pengaduan.kategori),
                          _buildInfoRow('Pelapor', widget.pengaduan.namaWarga),
                          _buildInfoRow('No. Telepon', widget.pengaduan.nomorTelepon),
                          _buildInfoRow('Alamat', widget.pengaduan.alamat),
                          _buildInfoRow('Tanggal Pengaduan', 
                            '${widget.pengaduan.tanggalPengaduan.day}/${widget.pengaduan.tanggalPengaduan.month}/${widget.pengaduan.tanggalPengaduan.year}'),
                          const SizedBox(height: 16),
                          const Text(
                            'Deskripsi:',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.darkGrey,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.pengaduan.deskripsi,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppTheme.darkGrey,
                            ),
                          ),
                          if (widget.pengaduan.fotoPath != null) ...[
                            const SizedBox(height: 16),
                            const Text(
                              'Foto:',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: AppTheme.darkGrey,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              height: 200,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: AppTheme.lightGrey,
                              ),
                              child: const Center(
                                child: Icon(
                                  Icons.image,
                                  size: 64,
                                  color: AppTheme.grey,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Update Status',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkGrey,
                            ),
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: selectedStatus,
                            decoration: const InputDecoration(
                              labelText: 'Status',
                              border: OutlineInputBorder(),
                            ),
                            items: ['pending', 'proses', 'selesai', 'ditolak']
                                .map((status) => DropdownMenuItem(
                                      value: status,
                                      child: Text(status.toUpperCase()),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedStatus = value!;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            controller: _catatanController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Catatan',
                              border: OutlineInputBorder(),
                              hintText: 'Tambahkan catatan untuk pengaduan ini...',
                            ),
                          ),
                          const SizedBox(height: 16),
                          CustomButton(
                            text: 'Update Status',
                            onPressed: _updateStatus,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.darkGrey,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: AppTheme.darkGrey,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
