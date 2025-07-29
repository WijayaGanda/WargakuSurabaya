import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/pengaduan_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/location_provider.dart';
import '../models/kategori_keluhan_model.dart';
import '../models/channel_model.dart';
import '../utils/app_theme.dart';
import '../widgets/app_header.dart';
import '../widgets/location_picker_bottom_sheet.dart';
import 'security_settings_screen.dart';
import 'riwayat_pengaduan_screen.dart';
import 'dart:io';

class PengaduanScreen extends StatefulWidget {
  const PengaduanScreen({super.key});

  @override
  State<PengaduanScreen> createState() => _PengaduanScreenState();
}

class _PengaduanScreenState extends State<PengaduanScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _isiPengaduanController = TextEditingController();
  final _lokasiController = TextEditingController();

  // OPD field controllers
  final _namaWargaController = TextEditingController();
  final _noTeleponController = TextEditingController();
  final _socialMediaController = TextEditingController();

  // Animation controller untuk refresh animation
  late AnimationController _refreshAnimationController;
  late Animation<double> _fadeAnimation;

  // Location data
  double? _selectedLatitude;
  double? _selectedLongitude;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _refreshAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _refreshAnimationController,
      curve: Curves.easeInOut,
    ));

    // Start animation
    _refreshAnimationController.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final pengaduanProvider = context.read<PengaduanProvider>();
      final authProvider = context.read<AuthProvider>();

      // Check if tokenMedcen is available
      if (authProvider.tokenMedcen == null ||
          authProvider.tokenMedcen!.isEmpty) {
        _showTokenMedcenWarningDialog();
        return;
      }

      if (authProvider.token != null) {
        // Check if user is OPD
        final isOPD = authProvider.isAdmin();
        pengaduanProvider.initializeDataWithOPD(
            authProvider.tokenMedcen!, authProvider.token!,
            isOPD: isOPD);

        // Set default tanggal pengaduan untuk OPD
        if (isOPD && pengaduanProvider.tanggalPengaduan == null) {
          final today = DateTime.now();
          final formattedDate =
              "${today.day.toString().padLeft(2, '0')}-${today.month.toString().padLeft(2, '0')}-${today.year}";
          pengaduanProvider.setTanggalPengaduan(formattedDate);
        }
      }
    });
  }

  @override
  void dispose() {
    _refreshAnimationController.dispose();
    _isiPengaduanController.dispose();
    _lokasiController.dispose();
    _namaWargaController.dispose();
    _noTeleponController.dispose();
    _socialMediaController.dispose();
    super.dispose();
  }

  // Fungsi untuk refresh halaman
  Future<void> _refreshPage() async {
    // Reset animation
    _refreshAnimationController.reset();

    // Tampilkan haptic feedback untuk pengalaman yang lebih baik
    if (mounted) {
      // Memberikan sedikit delay agar animasi terlihat smooth
      await Future.delayed(const Duration(milliseconds: 200));
    }

    // Clear semua controller text
    _isiPengaduanController.clear();
    _lokasiController.clear();
    _namaWargaController.clear();
    _noTeleponController.clear();
    _socialMediaController.clear();

    // Reset lokasi yang dipilih
    setState(() {
      _selectedLatitude = null;
      _selectedLongitude = null;
      _selectedImage = null;
    });

    // Reset semua data di provider
    if (mounted) {
      final pengaduanProvider = context.read<PengaduanProvider>();
      final authProvider = context.read<AuthProvider>();
      final locationProvider = context.read<LocationProvider>();

      // Clear semua data di provider
      pengaduanProvider.clearSelections();

      // Reset LocationProvider - hapus semua marker dan data lokasi
      locationProvider.clearAll();

      // Reload data fresh
      if (authProvider.token != null && authProvider.tokenMedcen != null) {
        final isOPD = authProvider.isAdmin();
        await pengaduanProvider.initializeDataWithOPD(
            authProvider.tokenMedcen!, authProvider.token!,
            isOPD: isOPD);

        // Set default tanggal pengaduan untuk OPD setelah refresh
        if (isOPD && pengaduanProvider.tanggalPengaduan == null) {
          final today = DateTime.now();
          final formattedDate =
              "${today.day.toString().padLeft(2, '0')}-${today.month.toString().padLeft(2, '0')}-${today.year}";
          pengaduanProvider.setTanggalPengaduan(formattedDate);
        }
      }
    }

    // Start animation after refresh
    if (mounted) {
      _refreshAnimationController.forward();
    }

    // Show success message
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(width: 8),
              Text('Halaman berhasil di-refresh'),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showTokenMedcenWarningDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.warning_rounded,
                  color: Colors.orange,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Perbarui Password',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkGrey,
                  ),
                ),
              ),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Untuk dapat menggunakan fitur pengaduan, Anda perlu memperbarui password agar sama dengan password Media Center.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.grey,
                  height: 1.5,
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Silakan pergi ke halaman pengaturan untuk memperbarui password Anda.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppTheme.darkGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to previous screen
              },
              child: const Text(
                'Nanti',
                style: TextStyle(color: AppTheme.grey),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(); // Go back to previous screen
                  // Navigate to security settings screen
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const SecuritySettingsScreen(),
                    ),
                  );
                },
                child: const Text(
                  'Perbarui Password',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showLocationPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: false, // Disable drag to prevent conflicts with map gestures
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LocationPickerBottomSheet(
        onLocationSelected: (address, latitude, longitude) {
          setState(() {
            _selectedLatitude = latitude;
            _selectedLongitude = longitude;
            _lokasiController.text = address;
          });
        },
      ),
    );
  }

  Future<void> _pickImage() async {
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
                      _getImage(ImageSource.camera);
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
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _getImage(ImageSource.gallery);
                    },
                    icon: const Icon(Icons.photo),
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

  Future<void> _getImage(ImageSource source) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: source);
    if (image != null) {
      setState(() {
        _selectedImage = File(image.path);
      });
    }
  }

  Future<void> _submitForm() async {
    // Validasi isi pengaduan
    if (_isiPengaduanController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Isi pengaduan harus diisi.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validasi form lainnya
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap periksa kembali form yang telah diisi.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validasi foto wajib
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Foto wajib dipilih untuk melaporkan keluhan.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validasi alamat tidak kosong
    if (_lokasiController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alamat harus diisi.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final pengaduanProvider = context.read<PengaduanProvider>();
    final authProvider = context.read<AuthProvider>();

    // Validasi tokenMedcen tersedia
    if (authProvider.tokenMedcen == null || authProvider.tokenMedcen!.isEmpty) {
      _showTokenMedcenWarningDialog();
      return;
    }

    // Ambil nilai dropdown yang dipilih
    final selectedKategori = pengaduanProvider.selectedKategori;
    final selectedTopik = pengaduanProvider.selectedTopik;
    final selectedInstansi = pengaduanProvider.selectedInstansi;
    final selectedKecamatan = pengaduanProvider.selectedKecamatan;
    final selectedKelurahan = pengaduanProvider.selectedKelurahan;

    // Validasi dropdown satu per satu untuk pesan yang lebih spesifik
    if (selectedKategori == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap pilih kategori keluhan.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedTopik == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap pilih topik keluhan.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedInstansi == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap pilih instansi terkait.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedKecamatan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap pilih kecamatan.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (selectedKelurahan == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Harap pilih kelurahan.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // Validasi tambahan untuk OPD
    if (authProvider.isAdmin()) {
      final selectedChannel = pengaduanProvider.selectedChannel;
      final selectedJenisKelamin = pengaduanProvider.selectedJenisKelamin;
      final tanggalPengaduan = pengaduanProvider.tanggalPengaduan;
      final namaWarga = pengaduanProvider.namaWarga;
      final noTelepon = pengaduanProvider.noTelepon;

      if (selectedChannel == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harap pilih channel pengaduan.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (selectedJenisKelamin == null || selectedJenisKelamin.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harap pilih jenis kelamin.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (tanggalPengaduan == null || tanggalPengaduan.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harap isi tanggal pengaduan.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (namaWarga == null || namaWarga.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harap isi nama warga.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      if (noTelepon == null || noTelepon.trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Harap isi nomor telepon.'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    try {
      final success = await pengaduanProvider.submitKeluhan(
        tokenMedcen: authProvider.tokenMedcen!,
        keluhan: _isiPengaduanController.text,
        alamat: _lokasiController.text,
        latitude: (_selectedLatitude ?? 0.0).toString(),
        longitude: (_selectedLongitude ?? 0.0).toString(),
        fotoPath: _selectedImage!.path,
      );

      if (mounted) {
        if (success) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Pengaduan berhasil dikirim!'),
              backgroundColor: Colors.green,
            ),
          );

          // Reset form
          _formKey.currentState!.reset();
          _isiPengaduanController.clear();
          _lokasiController.clear();
          setState(() {
            _selectedImage = null;
            _selectedLatitude = null;
            _selectedLongitude = null;
          });
          pengaduanProvider.clearSelections();

          // Navigate to riwayat pengaduan
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const RiwayatPengaduanScreen(),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primaryRed, AppTheme.primaryPink],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  return AppHeader(
                    title: authProvider.isAdmin()
                        ? 'Pengaduan OPD'
                        : 'Pengaduan Warga',
                    subtitle: 'Pemerintah Kota Surabaya',
                    showBookmark: true,
                  );
                },
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: RefreshIndicator(
                    onRefresh: _refreshPage,
                    color: AppTheme.primaryRed,
                    backgroundColor: Colors.white,
                    strokeWidth: 3.0,
                    displacement: 40.0,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(20),
                      child: FadeTransition(
                        opacity: _fadeAnimation,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Title section
                              const Text(
                                'Sampaikan Keluhan Anda',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.darkGrey,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Isi formulir berikut untuk menyampaikan keluhan atau aspirasi Anda',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.grey,
                                ),
                              ),
                              const SizedBox(height: 24),

                              // OPD-specific fields (only show if user is OPD) - MOVED TO TOP
                              Consumer<AuthProvider>(
                                builder: (context, authProvider, child) {
                                  if (!authProvider.isAdmin()) {
                                    return const SizedBox.shrink();
                                  }

                                  return Column(
                                    children: [
                                      _buildOPDFields(),
                                      const SizedBox(height: 24),
                                    ],
                                  );
                                },
                              ),

                              // Kategori Dropdown with Search
                              _buildSearchableDropdown<KategoriKeluhanModel>(
                                label: 'Kategori Keluhan *',
                                hint: 'Pilih Kategori',
                                items: context
                                    .watch<PengaduanProvider>()
                                    .kategoriList,
                                selectedValue: context
                                    .watch<PengaduanProvider>()
                                    .selectedKategori,
                                onChanged: (value) {
                                  final authProvider =
                                      context.read<AuthProvider>();
                                  context
                                      .read<PengaduanProvider>()
                                      .selectKategori(
                                        value,
                                        tokenMedcen: authProvider.tokenMedcen,
                                      );
                                },
                                displayText: (item) => item.namaKategori,
                                isLoading: context
                                    .watch<PengaduanProvider>()
                                    .isLoadingKategori,
                              ),
                              const SizedBox(height: 20),

                              // Topik Dropdown with Search
                              _buildSearchableDropdown<TopikKeluhanModel>(
                                label: 'Topik Keluhan *',
                                hint: context
                                            .watch<PengaduanProvider>()
                                            .selectedKategori ==
                                        null
                                    ? 'Pilih kategori terlebih dahulu'
                                    : 'Pilih Topik',
                                items: context
                                    .watch<PengaduanProvider>()
                                    .topikList,
                                selectedValue: context
                                    .watch<PengaduanProvider>()
                                    .selectedTopik,
                                onChanged: context
                                            .watch<PengaduanProvider>()
                                            .selectedKategori ==
                                        null
                                    ? null
                                    : (value) {
                                        context
                                            .read<PengaduanProvider>()
                                            .selectTopik(value);
                                      },
                                displayText: (item) => item.namaTopik,
                                isLoading: context
                                    .watch<PengaduanProvider>()
                                    .isLoadingTopik,
                                enabled: context
                                        .watch<PengaduanProvider>()
                                        .selectedKategori !=
                                    null,
                              ),
                              const SizedBox(height: 20),

                              // Auto-populated Jenis Topik
                              _buildAutoField(
                                label: 'Jenis Topik',
                                value: context
                                        .watch<PengaduanProvider>()
                                        .jenisTopik ??
                                    'Akan terisi otomatis setelah memilih topik',
                                isActive: context
                                        .watch<PengaduanProvider>()
                                        .jenisTopik !=
                                    null,
                              ),
                              const SizedBox(height: 20),

                              // Instansi Dropdown with Search
                              _buildSearchableDropdown<InstansiModel>(
                                label: 'Instansi Terkait *',
                                hint: context
                                        .watch<PengaduanProvider>()
                                        .instansiFiltered
                                        .isEmpty
                                    ? 'Pilih topik terlebih dahulu'
                                    : 'Pilih Instansi',
                                items: context
                                    .watch<PengaduanProvider>()
                                    .instansiFiltered,
                                selectedValue: context
                                    .watch<PengaduanProvider>()
                                    .selectedInstansi,
                                onChanged: context
                                        .watch<PengaduanProvider>()
                                        .instansiFiltered
                                        .isEmpty
                                    ? null
                                    : (value) {
                                        context
                                            .read<PengaduanProvider>()
                                            .selectInstansi(value);
                                      },
                                displayText: (item) => item.namaInstansi,
                                enabled: context
                                    .watch<PengaduanProvider>()
                                    .instansiFiltered
                                    .isNotEmpty,
                              ),
                              const SizedBox(height: 20),

                              // Isi Pengaduan
                              _buildTextField(
                                label: 'Isi Pengaduan *',
                                controller: _isiPengaduanController,
                                hintText: 'Jelaskan detail pengaduan Anda...',
                                maxLines: 5,
                                validator: (value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return 'Isi pengaduan harus diisi';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 20),

                              // Location section
                              _buildLocationSection(),
                              const SizedBox(height: 20),

                              // Kecamatan & Kelurahan dropdowns
                              Row(
                                children: [
                                  Expanded(
                                    child: Consumer2<PengaduanProvider,
                                        AuthProvider>(
                                      builder: (context, provider, authProvider,
                                          child) {
                                        return _buildSearchableDropdown<
                                            WilayahModel>(
                                          label: 'Kecamatan *',
                                          hint: 'Pilih Kecamatan',
                                          items: provider.kecamatanList,
                                          selectedValue:
                                              provider.selectedKecamatan,
                                          onChanged: (value) =>
                                              provider.selectKecamatan(value,
                                                  bearerToken:
                                                      authProvider.token),
                                          displayText: (item) => item.nama,
                                          isLoading:
                                              provider.isLoadingKecamatan,
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Consumer<PengaduanProvider>(
                                      builder: (context, provider, child) {
                                        return _buildSearchableDropdown<
                                            WilayahModel>(
                                          label: 'Kelurahan *',
                                          hint: provider.selectedKecamatan ==
                                                  null
                                              ? 'Pilih kecamatan terlebih dahulu'
                                              : 'Pilih Kelurahan',
                                          items: provider.kelurahanList,
                                          selectedValue:
                                              provider.selectedKelurahan,
                                          onChanged:
                                              provider.selectedKecamatan == null
                                                  ? null
                                                  : (value) => provider
                                                      .selectKelurahan(value),
                                          displayText: (item) => item.nama,
                                          isLoading:
                                              provider.isLoadingKelurahan,
                                          enabled: provider.selectedKecamatan !=
                                              null,
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              // Photo section
                              _buildPhotoSection(),
                              const SizedBox(height: 32),

                              // Submit button
                              _buildSubmitButton(),
                              const SizedBox(height: 20),
                            ],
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
      ),
    );
  }

  // Searchable dropdown widget
  Widget _buildSearchableDropdown<T>({
    required String label,
    required String hint,
    required List<T> items,
    required T? selectedValue,
    required ValueChanged<T?>? onChanged,
    required String Function(T) displayText,
    bool isLoading = false,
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
        Container(
          decoration: BoxDecoration(
            color: enabled
                ? AppTheme.lightGrey
                : AppTheme.lightGrey.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(8),
          ),
          child: InkWell(
            onTap:
                enabled && !isLoading && items.isNotEmpty && onChanged != null
                    ? () => _showSearchableDropdown<T>(
                          context: context,
                          title: label,
                          items: items,
                          selectedValue: selectedValue,
                          onChanged: onChanged,
                          displayText: displayText,
                        )
                    : null,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedValue != null ? displayText(selectedValue) : hint,
                      style: TextStyle(
                        fontSize: 14,
                        color: selectedValue != null
                            ? AppTheme.darkGrey
                            : (enabled
                                ? AppTheme.grey
                                : AppTheme.grey.withValues(alpha: 0.5)),
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  if (isLoading)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                            AlwaysStoppedAnimation<Color>(AppTheme.primaryRed),
                      ),
                    )
                  else
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: enabled
                          ? AppTheme.grey
                          : AppTheme.grey.withValues(alpha: 0.5),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Auto-filled field widget
  Widget _buildAutoField({
    required String label,
    required String value,
    bool isActive = false,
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
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: isActive
                ? AppTheme.lightGrey.withValues(alpha: 0.3)
                : AppTheme.lightGrey,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: isActive ? AppTheme.darkGrey : AppTheme.grey,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }

  // Show searchable dropdown modal
  void _showSearchableDropdown<T>({
    required BuildContext context,
    required String title,
    required List<T> items,
    required T? selectedValue,
    required ValueChanged<T> onChanged,
    required String Function(T) displayText,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _SearchableDropdownModal<T>(
        title: title,
        items: items,
        selectedValue: selectedValue,
        onChanged: onChanged,
        displayText: displayText,
      ),
    );
  }

  Widget _buildTextField({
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
            hintStyle: const TextStyle(color: AppTheme.grey),
            filled: true,
            fillColor: AppTheme.lightGrey,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          'Lokasi Kejadian *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.darkGrey,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _lokasiController,
          readOnly: true,
          onTap: _showLocationPicker,
          decoration: InputDecoration(
            hintText: 'Pilih lokasi kejadian',
            hintStyle: const TextStyle(color: AppTheme.grey),
            filled: true,
            fillColor: AppTheme.lightGrey,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            suffixIcon:
                const Icon(Icons.location_on, color: AppTheme.primaryRed),
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Lokasi kejadian harus dipilih';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Lampiran Foto *',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.darkGrey,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Pilih foto untuk mendukung pengaduan Anda',
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.grey,
          ),
        ),
        const SizedBox(height: 12),
        // Image picker or display
        InkWell(
          onTap: _pickImage,
          child: Container(
            width: double.infinity,
            height: 200,
            decoration: BoxDecoration(
              color: AppTheme.lightGrey,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppTheme.grey.withValues(alpha: 0.3),
                style: BorderStyle.solid,
              ),
            ),
            child: _selectedImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(
                      _selectedImage!,
                      fit: BoxFit.cover,
                    ),
                  )
                : const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo,
                        size: 48,
                        color: AppTheme.grey,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Ketuk untuk memilih foto',
                        style: TextStyle(
                          color: AppTheme.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (_selectedImage != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 16),
              const SizedBox(width: 4),
              const Text(
                'Foto terpilih',
                style: TextStyle(color: Colors.green, fontSize: 12),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => setState(() => _selectedImage = null),
                child: const Text('Hapus', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildSubmitButton() {
    return Consumer<PengaduanProvider>(
      builder: (context, provider, child) {
        final isSubmitting = provider.isSubmitting;

        return AnimatedScale(
          scale: isSubmitting ? 0.98 : 1.0,
          duration: const Duration(milliseconds: 150),
          child: Container(
            width: double.infinity,
            height: 50,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isSubmitting
                    ? [
                        AppTheme.grey.withValues(alpha: 0.6),
                        AppTheme.grey.withValues(alpha: 0.8)
                      ]
                    : [AppTheme.primaryRed, AppTheme.primaryPink],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.circular(25),
              boxShadow: isSubmitting
                  ? []
                  : [
                      BoxShadow(
                        color: AppTheme.primaryRed.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isSubmitting ? null : _submitForm,
                borderRadius: BorderRadius.circular(25),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Center(
                    key: ValueKey(isSubmitting),
                    child: isSubmitting
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                ),
                              ),
                              SizedBox(width: 12),
                              Text(
                                'Mengirim Pengaduan...',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            'Kirim Pengaduan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOPDFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Title untuk OPD fields
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.blue.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.admin_panel_settings,
                color: Colors.blue,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Data Warga dan Pengaduan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Row for Tanggal Pengaduan and Channel
        Row(
          children: [
            // Tanggal Pengaduan
            Expanded(
              flex: 1,
              child: Consumer<PengaduanProvider>(
                builder: (context, provider, child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tanggal Pengaduan *',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.darkGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            final formattedDate =
                                "${picked.day.toString().padLeft(2, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.year}";
                            provider.setTanggalPengaduan(formattedDate);
                          }
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: AppTheme.lightGrey,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            provider.tanggalPengaduan ?? 'Pilih Tanggal',
                            style: TextStyle(
                              color: provider.tanggalPengaduan != null
                                  ? AppTheme.darkGrey
                                  : AppTheme.grey,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 12),

            // Channel dropdown
            Expanded(
              flex: 1,
              child: Consumer<PengaduanProvider>(
                builder: (context, provider, child) {
                  return _buildSearchableDropdown<ChannelModel>(
                    label: 'Channel *',
                    hint: 'Pilih Channel',
                    items: provider.channelList,
                    selectedValue: provider.selectedChannel,
                    onChanged: (value) => provider.selectChannel(value),
                    displayText: (item) => item.name,
                    isLoading: provider.isLoadingChannel,
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Row for Nama Warga and Jenis Kelamin
        Row(
          children: [
            // Nama Warga
            Expanded(
              flex: 1,
              child: Consumer<PengaduanProvider>(
                builder: (context, provider, child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Nama Warga *',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.darkGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _namaWargaController,
                        decoration: InputDecoration(
                          hintText: 'Masukkan nama warga',
                          hintStyle: const TextStyle(color: AppTheme.grey),
                          filled: true,
                          fillColor: AppTheme.lightGrey,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                        onChanged: (value) {
                          provider.setNamaWarga(value);
                          debugPrint('Nama warga changed: $value');
                        },
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nama warga harus diisi';
                          }
                          return null;
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 12),

            // Jenis Kelamin dropdown
            Expanded(
              flex: 1,
              child: Consumer<PengaduanProvider>(
                builder: (context, provider, child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jenis Kelamin *',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.darkGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: provider.selectedJenisKelamin,
                        decoration: InputDecoration(
                          hintText: 'Pilih',
                          hintStyle: const TextStyle(color: AppTheme.grey),
                          filled: true,
                          fillColor: AppTheme.lightGrey,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                        ),
                        items: ['Laki-laki', 'Perempuan']
                            .map((jenisKelamin) => DropdownMenuItem(
                                  value: jenisKelamin,
                                  child: Text(
                                    jenisKelamin,
                                    style: const TextStyle(fontSize: 14),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ))
                            .toList(),
                        onChanged: (value) =>
                            provider.selectJenisKelamin(value),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Jenis kelamin harus dipilih';
                          }
                          return null;
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Row for No Telepon and Social Media
        Row(
          children: [
            // No Telepon
            Expanded(
              flex: 1,
              child: Consumer<PengaduanProvider>(
                builder: (context, provider, child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'No Telepon *',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.darkGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _noTeleponController,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          hintText: 'Masukkan nomor telepon',
                          hintStyle: const TextStyle(color: AppTheme.grey),
                          filled: true,
                          fillColor: AppTheme.lightGrey,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                        onChanged: (value) {
                          provider.setNoTelepon(value);
                          debugPrint('No telepon changed: $value');
                        },
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Nomor telepon harus diisi';
                          }
                          return null;
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(width: 12),

            // Social Media input
            Expanded(
              flex: 1,
              child: Consumer<PengaduanProvider>(
                builder: (context, provider, child) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Social Media',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.darkGrey,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _socialMediaController,
                        decoration: InputDecoration(
                          hintText: 'Masukkan akun social media',
                          hintStyle: const TextStyle(color: AppTheme.grey),
                          filled: true,
                          fillColor: AppTheme.lightGrey,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                        onChanged: (value) {
                          provider.setSocialMedia(value);
                          debugPrint('Social media changed: $value');
                        },
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Searchable dropdown modal widget
class _SearchableDropdownModal<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final T? selectedValue;
  final ValueChanged<T> onChanged;
  final String Function(T) displayText;

  const _SearchableDropdownModal({
    required this.title,
    required this.items,
    required this.selectedValue,
    required this.onChanged,
    required this.displayText,
  });

  @override
  State<_SearchableDropdownModal<T>> createState() =>
      _SearchableDropdownModalState<T>();
}

class _SearchableDropdownModalState<T>
    extends State<_SearchableDropdownModal<T>> {
  late TextEditingController _searchController;
  List<T> _filteredItems = [];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filteredItems = widget.items;
    _searchController.addListener(_filterItems);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterItems() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredItems = widget.items
          .where(
              (item) => widget.displayText(item).toLowerCase().contains(query))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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
              gradient: LinearGradient(
                colors: [AppTheme.primaryRed, AppTheme.primaryPink],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Search field
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Cari...',
                      prefixIcon: Icon(Icons.search, color: AppTheme.grey),
                      border: InputBorder.none,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // List
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _filteredItems.length,
              itemBuilder: (context, index) {
                final item = _filteredItems[index];
                final isSelected = item == widget.selectedValue;

                return Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  elevation: 0,
                  color: isSelected
                      ? AppTheme.primaryRed.withValues(alpha: 0.1)
                      : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color:
                          isSelected ? AppTheme.primaryRed : AppTheme.lightGrey,
                      width: 1,
                    ),
                  ),
                  child: ListTile(
                    title: Text(
                      widget.displayText(item),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                        color: isSelected
                            ? AppTheme.primaryRed
                            : AppTheme.darkGrey,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle,
                            color: AppTheme.primaryRed)
                        : null,
                    onTap: () {
                      widget.onChanged(item);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
