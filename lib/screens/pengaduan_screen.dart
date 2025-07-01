import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/app_header.dart';

class PengaduanScreen extends StatefulWidget {
  const PengaduanScreen({super.key});

  @override
  State<PengaduanScreen> createState() => _PengaduanScreenState();
}

class _PengaduanScreenState extends State<PengaduanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _isiPengaduanController = TextEditingController();
  final _lokasiController = TextEditingController();

  String? _selectedKategori;
  String? _selectedTopik;
  String? _selectedJenisTopik;
  String? _selectedInstansi;
  String? _selectedKecamatan;
  String? _selectedKelurahan;
  final List<String> _selectedImages = [];

  // Data dummy untuk dropdown
  final List<String> _kategoriList = [
    'Infrastruktur',
    'Pelayanan Publik',
    'Lingkungan',
    'Transportasi',
    'Kesehatan',
    'Pendidikan',
    'Lainnya'
  ];

  final Map<String, List<String>> _topikMap = {
    'Infrastruktur': ['Jalan Rusak', 'Lampu Jalan', 'Drainase', 'Jembatan'],
    'Pelayanan Publik': ['Administrasi', 'Perizinan', 'Pajak', 'Retribusi'],
    'Lingkungan': ['Sampah', 'Pencemaran', 'Kebersihan', 'Penghijauan'],
    'Transportasi': [
      'Angkutan Umum',
      'Parkir',
      'Rambu Lalu Lintas',
      'Terminal'
    ],
    'Kesehatan': ['Puskesmas', 'Posyandu', 'Sanitasi', 'Air Bersih'],
    'Pendidikan': ['Sekolah', 'Perpustakaan', 'Fasilitas Pendidikan'],
    'Lainnya': ['Keamanan', 'Sosial', 'Ekonomi', 'Budaya']
  };

  final Map<String, List<String>> _jenisTopikMap = {
    'Jalan Rusak': ['Berlubang', 'Retak', 'Ambles', 'Bergelombang'],
    'Lampu Jalan': ['Mati', 'Redup', 'Berkedip', 'Rusak'],
    'Drainase': ['Tersumbat', 'Rusak', 'Bau', 'Meluap'],
    'Administrasi': ['Lambat', 'Berbelit', 'Tidak Jelas', 'Ditolak'],
    'Sampah': ['Menumpuk', 'Tidak Diangkut', 'Berserakan', 'Bau'],
    'Jembatan': ['Rusak', 'Retak', 'Licin', 'Tidak Aman'],
    'Perizinan': ['Lambat', 'Berbelit', 'Mahal', 'Tidak Jelas'],
    'Pencemaran': ['Air', 'Udara', 'Suara', 'Tanah'],
    'Angkutan Umum': ['Tidak Teratur', 'Rusak', 'Tidak Nyaman', 'Mahal']
  };

  final List<String> _instansiList = [
    'Dinas Pekerjaan Umum',
    'Dinas Lingkungan Hidup',
    'Dinas Perhubungan',
    'Dinas Kesehatan',
    'Dinas Pendidikan',
    'Dinas Kependudukan dan Pencatatan Sipil',
    'Dinas Penanaman Modal dan PTSP',
    'Satpol PP',
    'Dinas Sosial'
  ];

  final List<String> _kecamatanList = [
    'Asemrowo',
    'Benowo',
    'Bubutan',
    'Bulak',
    'Dukuh Pakis',
    'Gayungan',
    'Genteng',
    'Gubeng',
    'Gununganyar',
    'Jambangan',
    'Karang Pilang',
    'Kenjeran',
    'Krembangan',
    'Lakarsantri',
    'Mulyorejo',
    'Pabean Cantian',
    'Pakal',
    'Rungkut',
    'Sambikerep',
    'Sawahan',
    'Semampir',
    'Simokerto',
    'Sukolilo',
    'Sukomanunggal',
    'Tambaksari',
    'Tandes',
    'Tegalsari',
    'Tenggilis Mejoyo',
    'Wiyung',
    'Wonocolo',
    'Wonokromo'
  ];

  final Map<String, List<String>> _kelurahanMap = {
    'Gubeng': [
      'Gubeng',
      'Airlangga',
      'Barata Jaya',
      'Mojo',
      'Pucang Sewu',
      'Kertajaya'
    ],
    'Sukolilo': [
      'Sukolilo',
      'Medokan Ayu',
      'Menur Pumpungan',
      'Nginden Jangkungan',
      'Semolowaru',
      'Klampis Ngasem'
    ],
    'Wonokromo': [
      'Wonokromo',
      'Darmo',
      'Jagir',
      'Ngagel',
      'Ngagel Rejo',
      'Sawunggaling'
    ],
    'Bubutan': [
      'Bubutan',
      'Gundih',
      'Jepara',
      'Tembok Dukuh',
      'Alun-Alun Contong'
    ],
    'Sawahan': ['Sawahan', 'Banyu Urip', 'Kupang Krajan', 'Pakis', 'Petemon'],
    'Genteng': ['Genteng', 'Embong Kaliasin', 'Kapasari', 'Ketabang', 'Peneleh']
  };

  @override
  void dispose() {
    _isiPengaduanController.dispose();
    _lokasiController.dispose();
    super.dispose();
  }

  List<String> _getTopikList() {
    if (_selectedKategori == null) return [];
    return _topikMap[_selectedKategori] ?? [];
  }

  List<String> _getJenisTopikList() {
    if (_selectedTopik == null) return [];
    return _jenisTopikMap[_selectedTopik] ?? [];
  }

  List<String> _getKelurahanList() {
    if (_selectedKecamatan == null) return [];
    return _kelurahanMap[_selectedKecamatan] ?? [];
  }

  void _selectImages() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Pilih Sumber Gambar',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _addDummyImage('camera');
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Kamera'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _addDummyImage('gallery');
                    },
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Galeri'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primaryRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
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

  void _addDummyImage(String source) {
    if (_selectedImages.length < 5) {
      setState(() {
        _selectedImages
            .add('dummy_image_${_selectedImages.length + 1}_$source.jpg');
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maksimal 5 foto'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _openMaps() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Row(
          children: [
            Icon(Icons.location_on, color: AppTheme.primaryRed),
            SizedBox(width: 8),
            Text('Pilih Lokasi'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 200,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.map_outlined,
                    size: 64,
                    color: AppTheme.primaryRed,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Peta Interaktif',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.darkGrey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'Fitur peta akan tersedia setelah integrasi dengan Google Maps API',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppTheme.grey,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            // Dummy location options
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lokasi Umum di Surabaya:',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      _buildLocationChip('Balai Kota Surabaya'),
                      _buildLocationChip('Tugu Pahlawan'),
                      _buildLocationChip('Jembatan Suramadu'),
                      _buildLocationChip('Terminal Bungurasih'),
                    ],
                  ),
                ],
              ),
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

  Widget _buildLocationChip(String location) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _lokasiController.text = location;
        });
        Navigator.of(context).pop();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppTheme.primaryRed.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.primaryRed.withValues(alpha: 0.3)),
        ),
        child: Text(
          location,
          style: const TextStyle(
            fontSize: 10,
            color: AppTheme.primaryRed,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  void _submitPengaduan() {
    if (_formKey.currentState!.validate()) {
      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryRed),
        ),
      );

      // Simulate API call
      Future.delayed(const Duration(seconds: 2), () {
        if (!mounted) return;
        Navigator.of(context).pop(); // Close loading

        // Show success dialog
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 64,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Pengaduan Berhasil Dikirim!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Pengaduan Anda akan segera ditinjau oleh instansi terkait.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _resetForm();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryRed,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
          ),
        );
      });
    }
  }

  void _resetForm() {
    _formKey.currentState!.reset();
    setState(() {
      _selectedKategori = null;
      _selectedTopik = null;
      _selectedJenisTopik = null;
      _selectedInstansi = null;
      _selectedKecamatan = null;
      _selectedKelurahan = null;
      _selectedImages.clear();
    });
    _isiPengaduanController.clear();
    _lokasiController.clear();
  }

  // Helper methods untuk membangun widget form
  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
    FormFieldValidator<String>? validator,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.darkGrey,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: value,
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(item),
            );
          }).toList(),
          onChanged: enabled ? onChanged : null,
          validator: validator,
          decoration: InputDecoration(
            hintText:
                enabled ? 'Pilih $label' : 'Pilih kategori terlebih dahulu',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.lightGrey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.lightGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppTheme.primaryRed, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.lightGrey),
            ),
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey.shade100,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          icon: const Icon(Icons.keyboard_arrow_down),
          isExpanded: true,
        ),
      ],
    );
  }

  Widget _buildTextAreaField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    int maxLines = 1,
    FormFieldValidator<String>? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.darkGrey,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hintText,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.lightGrey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppTheme.lightGrey),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide:
                  const BorderSide(color: AppTheme.primaryRed, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.red),
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lokasi Kejadian',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.darkGrey,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _lokasiController,
                decoration: InputDecoration(
                  hintText: 'Alamat atau deskripsi lokasi',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.lightGrey),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppTheme.lightGrey),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide:
                        const BorderSide(color: AppTheme.primaryRed, width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Container(
              height: 50,
              width: 50,
              decoration: BoxDecoration(
                color: AppTheme.primaryRed,
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                onPressed: _openMaps,
                icon: const Icon(
                  Icons.location_on,
                  color: Colors.white,
                ),
                tooltip: 'Pilih dari peta',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Lampiran Foto',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppTheme.darkGrey,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Opsional',
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.orange,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Maksimal 5 foto untuk mendukung pengaduan Anda',
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.grey,
          ),
        ),
        const SizedBox(height: 12),

        // Add Photo Button
        InkWell(
          onTap: _selectedImages.length < 5 ? _selectImages : null,
          child: Container(
            width: double.infinity,
            height: 120,
            decoration: BoxDecoration(
              color: _selectedImages.length < 5
                  ? Colors.grey.shade50
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _selectedImages.length < 5
                    ? AppTheme.lightGrey
                    : AppTheme.grey,
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 40,
                  color: _selectedImages.length < 5
                      ? AppTheme.primaryRed
                      : AppTheme.grey,
                ),
                const SizedBox(height: 8),
                Text(
                  _selectedImages.length < 5
                      ? 'Tambah Foto'
                      : 'Maksimal 5 foto',
                  style: TextStyle(
                    color: _selectedImages.length < 5
                        ? AppTheme.primaryRed
                        : AppTheme.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Selected Images List
        if (_selectedImages.isNotEmpty) ...[
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.check_circle,
                        color: Colors.green, size: 16),
                    const SizedBox(width: 8),
                    Text(
                      '${_selectedImages.length} foto dipilih',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...List.generate(_selectedImages.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        const Icon(Icons.image, color: Colors.green, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _selectedImages[index],
                            style: const TextStyle(
                                fontSize: 12, color: Colors.green),
                          ),
                        ),
                        IconButton(
                          onPressed: () => _removeImage(index),
                          icon: const Icon(Icons.close,
                              color: Colors.red, size: 16),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  );
                }),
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
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.primaryGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              const AppHeader(
                title: 'Pengaduan',
                subtitle: 'Pemerintah Kota Surabaya',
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
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Info Section
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: const Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.info_outline,
                                        color: Colors.blue),
                                    SizedBox(width: 8),
                                    Text(
                                      'Form Pengaduan',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Sampaikan keluhan, masukan, dan saran Anda untuk perbaikan pelayanan publik di Kota Surabaya.',
                                  style: TextStyle(
                                      fontSize: 12, color: Colors.blue),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Kategori Dropdown
                          _buildDropdownField(
                            label: 'Kategori Pengaduan *',
                            value: _selectedKategori,
                            items: _kategoriList,
                            onChanged: (value) {
                              setState(() {
                                _selectedKategori = value;
                                _selectedTopik = null;
                                _selectedJenisTopik = null;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Kategori harus dipilih';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Topik Dropdown
                          _buildDropdownField(
                            label: 'Topik Pengaduan *',
                            value: _selectedTopik,
                            items: _getTopikList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedTopik = value;
                                _selectedJenisTopik = null;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Topik harus dipilih';
                              }
                              return null;
                            },
                            enabled: _selectedKategori != null,
                          ),
                          const SizedBox(height: 16),

                          // Jenis Topik Dropdown
                          _buildDropdownField(
                            label: 'Jenis Topik *',
                            value: _selectedJenisTopik,
                            items: _getJenisTopikList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedJenisTopik = value;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Jenis topik harus dipilih';
                              }
                              return null;
                            },
                            enabled: _selectedTopik != null,
                          ),
                          const SizedBox(height: 16),

                          // Instansi Dropdown
                          _buildDropdownField(
                            label: 'Instansi Tujuan *',
                            value: _selectedInstansi,
                            items: _instansiList,
                            onChanged: (value) {
                              setState(() {
                                _selectedInstansi = value;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Instansi harus dipilih';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Isi Pengaduan TextArea
                          _buildTextAreaField(
                            label: 'Isi Pengaduan *',
                            controller: _isiPengaduanController,
                            hintText: 'Jelaskan detail pengaduan Anda...',
                            maxLines: 5,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Isi pengaduan harus diisi';
                              }
                              if (value.trim().length < 10) {
                                return 'Isi pengaduan minimal 10 karakter';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Lokasi Section
                          _buildLocationSection(),
                          const SizedBox(height: 16),

                          // Kecamatan Dropdown
                          _buildDropdownField(
                            label: 'Kecamatan *',
                            value: _selectedKecamatan,
                            items: _kecamatanList,
                            onChanged: (value) {
                              setState(() {
                                _selectedKecamatan = value;
                                _selectedKelurahan = null;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Kecamatan harus dipilih';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),

                          // Kelurahan Dropdown
                          _buildDropdownField(
                            label: 'Kelurahan *',
                            value: _selectedKelurahan,
                            items: _getKelurahanList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedKelurahan = value;
                              });
                            },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Kelurahan harus dipilih';
                              }
                              return null;
                            },
                            enabled: _selectedKecamatan != null,
                          ),
                          const SizedBox(height: 16),

                          // Lampiran Foto Section
                          _buildImageSection(),
                          const SizedBox(height: 30),

                          // Submit Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _submitPengaduan,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primaryRed,
                                foregroundColor: Colors.white,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.send),
                                  SizedBox(width: 8),
                                  Text(
                                    'Kirim Pengaduan',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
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
      ),
    );
  }
}
