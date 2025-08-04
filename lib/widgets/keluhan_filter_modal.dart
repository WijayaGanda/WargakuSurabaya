import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../utils/app_theme.dart';

class KeluhanFilterModal extends StatefulWidget {
  final String keyword;
  final String nomorTiket;
  final String selectedKecamatan;
  final String selectedKelurahan;
  final String selectedStatus;
  final String selectedKategori;
  final String selectedTopik;
  final String selectedRole; // Tambah parameter role
  final DateTime? startDate;
  final DateTime? endDate;
  final List<String> availableKecamatan;
  final List<String> availableKelurahan;
  final List<String> availableStatus;
  final List<String> availableKategori;
  final List<String> availableTopik;
  final DateTimeRange? availableDateRange; // Tambahkan parameter ini
  final bool showRoleFilter; // Tambahan untuk kontrol visibility role filter
  final Function({
    String? keyword,
    String? nomorTiket,
    String? kecamatan,
    String? kelurahan,
    String? status,
    String? kategori,
    String? topik,
    String? role, // Tambah parameter role
    DateTime? startDate,
    DateTime? endDate,
  }) onApply;

  const KeluhanFilterModal({
    super.key,
    required this.keyword,
    required this.nomorTiket,
    required this.selectedKecamatan,
    required this.selectedKelurahan,
    required this.selectedStatus,
    required this.selectedKategori,
    required this.selectedTopik,
    required this.selectedRole, // Tambah ke constructor
    required this.startDate,
    required this.endDate,
    required this.availableKecamatan,
    required this.availableKelurahan,
    required this.availableStatus,
    required this.availableKategori,
    required this.availableTopik,
    required this.availableDateRange, // Tambahkan parameter ini
    required this.onApply,
    this.showRoleFilter = true, // Default show role filter
  });

  @override
  State<KeluhanFilterModal> createState() => _KeluhanFilterModalState();
}

class _KeluhanFilterModalState extends State<KeluhanFilterModal> {
  late TextEditingController _keywordController;
  late TextEditingController _nomorTiketController;
  late String _selectedKecamatan;
  late String _selectedKelurahan;
  late String _selectedStatus;
  late String _selectedKategori;
  late String _selectedTopik;
  late String _selectedRole; // Tambah state role
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _keywordController = TextEditingController(text: widget.keyword);
    _nomorTiketController = TextEditingController(text: widget.nomorTiket);
    _selectedKecamatan = widget.selectedKecamatan;
    _selectedKelurahan = widget.selectedKelurahan;
    _selectedStatus = widget.selectedStatus;
    _selectedKategori = widget.selectedKategori;
    _selectedTopik = widget.selectedTopik;
    _selectedRole = widget.selectedRole; // Initialize role
    _startDate = widget.startDate;
    _endDate = widget.endDate;
  }

  @override
  void dispose() {
    _keywordController.dispose();
    _nomorTiketController.dispose();
    super.dispose();
  }

  void _resetFilter() {
    setState(() {
      _keywordController.clear();
      _nomorTiketController.clear();
      _selectedKecamatan = '';
      _selectedKelurahan = '';
      _selectedStatus = '';
      _selectedKategori = '';
      _selectedTopik = '';
      // Hanya reset role jika role filter ditampilkan
      if (widget.showRoleFilter) {
        _selectedRole = '';
      }
      _startDate = null;
      _endDate = null;
    });
    // Langsung terapkan reset dan tutup modal
    widget.onApply(
      keyword: _keywordController.text,
      nomorTiket: _nomorTiketController.text,
      kecamatan: _selectedKecamatan,
      kelurahan: _selectedKelurahan,
      status: _selectedStatus,
      kategori: _selectedKategori,
      topik: _selectedTopik,
      role: _selectedRole,
      startDate: _startDate,
      endDate: _endDate,
    );
    Navigator.pop(context);
  }

  void _applyFilter() {
    widget.onApply(
      keyword: _keywordController.text,
      nomorTiket: _nomorTiketController.text,
      kecamatan: _selectedKecamatan,
      kelurahan: _selectedKelurahan,
      status: _selectedStatus,
      kategori: _selectedKategori,
      topik: _selectedTopik,
      role: _selectedRole, // Tambah role parameter
      startDate: _startDate,
      endDate: _endDate,
    );
    Navigator.pop(context);
  }

  Future<void> _selectDate(bool isStartDate) async {
    // Gunakan date range yang tersedia dari data pengaduan user
    final dateRange = widget.availableDateRange;

    // Jika tidak ada data keluhan, disable date picker
    if (dateRange == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Belum ada data pengaduan untuk filter tanggal'),
          backgroundColor: AppTheme.primaryRed,
        ),
      );
      return;
    }

    DateTime initialDate;
    if (isStartDate) {
      initialDate = _startDate ?? dateRange.start;
    } else {
      initialDate = _endDate ?? dateRange.end;
    }

    // Pastikan initial date berada dalam range yang valid
    if (initialDate.isBefore(dateRange.start)) {
      initialDate = dateRange.start;
    } else if (initialDate.isAfter(dateRange.end)) {
      initialDate = dateRange.end;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: dateRange.start, // Tanggal minimal dari data pengaduan user
      lastDate: dateRange.end, // Tanggal maksimal dari data pengaduan user
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryRed,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // Jika tanggal mulai lebih besar dari tanggal akhir, reset tanggal akhir
          if (_endDate != null && picked.isAfter(_endDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Filter kelurahan berdasarkan kecamatan yang dipilih
    List<String> filteredKelurahan = widget.availableKelurahan
        .where((kelurahan) =>
            _selectedKecamatan.isEmpty ||
            kelurahan.contains(_selectedKecamatan))
        .toList();

    return SafeArea(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.filter_alt_rounded, color: Colors.white),
                  const SizedBox(width: 8),
                  const Text(
                    "Filter Pengaduan",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Kata Kunci
                    _buildSectionTitle("Kata Kunci"),
                    TextField(
                      controller: _keywordController,
                      decoration: InputDecoration(
                        hintText: 'Cari pengaduan...',
                        prefixIcon:
                            const Icon(Icons.search, color: AppTheme.grey),
                        filled: true,
                        fillColor: AppTheme.lightGrey,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Nomor Tiket
                    _buildSectionTitle("Nomor Tiket"),
                    TextField(
                      controller: _nomorTiketController,
                      decoration: InputDecoration(
                        hintText: 'Masukkan nomor tiket...',
                        prefixIcon: const Icon(Icons.confirmation_number,
                            color: AppTheme.grey),
                        filled: true,
                        fillColor: AppTheme.lightGrey,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      // keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),

                    // Jenis Pengadu - hanya tampil untuk admin/OPD
                    if (widget.showRoleFilter) ...[
                      _buildSectionTitle("Kategori Pelapor"),
                      _buildDropdown(
                        value: _selectedRole,
                        items: const ['warga', 'opd'],
                        hint: 'Pilih Kategori Pelapor',
                        onChanged: (value) =>
                            setState(() => _selectedRole = value ?? ''),
                        displayMapper: (value) {
                          switch (value) {
                            case 'warga':
                              return 'Warga';
                            case 'opd':
                              return 'OPD/Petugas';
                            default:
                              return value;
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Status
                    _buildSectionTitle("Status"),
                    _buildDropdown(
                      value: _selectedStatus,
                      items: widget.availableStatus,
                      hint: 'Pilih Status',
                      onChanged: (value) =>
                          setState(() => _selectedStatus = value ?? ''),
                    ),
                    const SizedBox(height: 16),

                    // Kategori
                    _buildSectionTitle("Kategori"),
                    _buildDropdown(
                      value: _selectedKategori,
                      items: widget.availableKategori,
                      hint: 'Pilih Kategori',
                      onChanged: (value) =>
                          setState(() => _selectedKategori = value ?? ''),
                    ),
                    const SizedBox(height: 16),

                    // Topik
                    _buildSectionTitle("Topik"),
                    _buildDropdown(
                      value: _selectedTopik,
                      items: widget.availableTopik,
                      hint: 'Pilih Topik',
                      onChanged: (value) =>
                          setState(() => _selectedTopik = value ?? ''),
                    ),
                    const SizedBox(height: 16),

                    // Kecamatan
                    _buildSectionTitle("Kecamatan"),
                    _buildDropdown(
                      value: _selectedKecamatan,
                      items: widget.availableKecamatan,
                      hint: 'Pilih Kecamatan',
                      onChanged: (value) {
                        setState(() {
                          _selectedKecamatan = value ?? '';
                          // Reset kelurahan jika kecamatan berubah
                          if (_selectedKelurahan.isNotEmpty) {
                            _selectedKelurahan = '';
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // Kelurahan
                    _buildSectionTitle("Kelurahan"),
                    _buildDropdown(
                      value: _selectedKelurahan,
                      items: filteredKelurahan,
                      hint: 'Pilih Kelurahan',
                      onChanged: (value) =>
                          setState(() => _selectedKelurahan = value ?? ''),
                      enabled: _selectedKecamatan.isNotEmpty,
                    ),
                    const SizedBox(height: 16),

                    // Rentang Tanggal
                    _buildSectionTitle("Rentang Tanggal"),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDateField(
                            label: "Dari",
                            date: _startDate,
                            onTap: () => _selectDate(true),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDateField(
                            label: "Sampai",
                            date: _endDate,
                            onTap: () => _selectDate(false),
                            enabled: _startDate != null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            // Action Buttons
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    offset: Offset(0, -2),
                    blurRadius: 10,
                    color: Colors.black12,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _resetFilter,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: AppTheme.primaryRed),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Reset',
                        style: TextStyle(
                          color: AppTheme.primaryRed,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton(
                      onPressed: _applyFilter,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppTheme.primaryRed,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Terapkan Filter',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 16,
          color: AppTheme.darkGrey,
        ),
      ),
    );
  }

  Widget _buildDropdown({
    required String value,
    required List<String> items,
    required String hint,
    required ValueChanged<String?> onChanged,
    bool enabled = true,
    String Function(String)? displayMapper, // Tambah parameter displayMapper
  }) {
    return Container(
      decoration: BoxDecoration(
        color: enabled ? AppTheme.lightGrey : Colors.grey[100],
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonFormField<String>(
        value: value.isEmpty ? null : value,
        decoration: InputDecoration(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          border: InputBorder.none,
          hintText: hint,
        ),
        items: [
          DropdownMenuItem<String>(
            value: '',
            child: Text('Semua $hint'),
          ),
          ...items.map((item) => DropdownMenuItem<String>(
                value: item,
                child: Text(displayMapper != null ? displayMapper(item) : item),
              )),
        ],
        onChanged: enabled ? onChanged : null,
        isExpanded: true,
      ),
    );
  }

  Widget _buildDateField({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    bool enabled = true,
  }) {
    // Check if date range is available
    final dateRange = widget.availableDateRange;
    final isDateRangeAvailable = dateRange != null;
    final actualEnabled = enabled && isDateRangeAvailable;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: actualEnabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: actualEnabled ? AppTheme.lightGrey : Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  color: actualEnabled ? AppTheme.grey : Colors.grey[400],
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    date != null
                        ? DateFormat('dd/MM/yyyy').format(date)
                        : label,
                    style: TextStyle(
                      color: date != null
                          ? AppTheme.darkGrey
                          : (actualEnabled ? AppTheme.grey : Colors.grey[400]),
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Show date range info
        if (isDateRangeAvailable) ...[
          const SizedBox(height: 4),
          Text(
            'Rentang: ${DateFormat('dd/MM/yyyy').format(dateRange.start)} - ${DateFormat('dd/MM/yyyy').format(dateRange.end)}',
            style: TextStyle(
              fontSize: 10,
              color: AppTheme.grey.withValues(alpha: 0.8),
              fontStyle: FontStyle.italic,
            ),
          ),
        ] else ...[
          const SizedBox(height: 4),
          Text(
            'Belum ada data pengaduan',
            style: TextStyle(
              fontSize: 10,
              color: Colors.red.withValues(alpha: 0.7),
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }
}
