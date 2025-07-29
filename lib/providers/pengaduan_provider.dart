import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/kategori_keluhan_model.dart';
import '../models/keluhan_submission_model.dart';
import '../models/channel_model.dart';

class PengaduanProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  // Loading states
  bool _isLoadingKategori = false;
  bool _isLoadingTopik = false;
  bool _isLoadingKecamatan = false;
  bool _isLoadingKelurahan = false;
  bool _isLoadingInstansi = false;
  bool _isLoadingChannel = false;
  bool _isSubmitting = false;

  // Data
  List<KategoriKeluhanModel> _kategoriList = [];
  List<TopikKeluhanModel> _topikList = [];
  List<WilayahModel> _kecamatanList = [];
  List<WilayahModel> _kelurahanList = [];
  List<InstansiModel> _instansiList = [];
  List<ChannelModel> _channelList = [];

  // Error messages
  String? _errorMessage;

  // Submission response data
  String? _successMessage;
  String? _noTicket;
  String? _tanggalKeluhan;

  // Selected values
  KategoriKeluhanModel? _selectedKategori;
  TopikKeluhanModel? _selectedTopik;
  WilayahModel? _selectedKecamatan;
  WilayahModel? _selectedKelurahan;
  InstansiModel? _selectedInstansi;

  // OPD-specific fields
  ChannelModel? _selectedChannel;
  String? _selectedJenisKelamin;
  String? _socialMedia;
  String? _tanggalPengaduan;
  String? _namaWarga;
  String? _noTelepon;

  // Auto-populated fields
  String? _jenisTopik;
  List<InstansiModel> _instansiFiltered = [];

  // Getters
  bool get isLoadingKategori => _isLoadingKategori;
  bool get isLoadingTopik => _isLoadingTopik;
  bool get isLoadingKecamatan => _isLoadingKecamatan;
  bool get isLoadingKelurahan => _isLoadingKelurahan;
  bool get isLoadingInstansi => _isLoadingInstansi;
  bool get isLoadingChannel => _isLoadingChannel;
  bool get isSubmitting => _isSubmitting;

  List<KategoriKeluhanModel> get kategoriList => _kategoriList;
  List<TopikKeluhanModel> get topikList => _topikList;
  List<WilayahModel> get kecamatanList => _kecamatanList;
  List<WilayahModel> get kelurahanList => _kelurahanList;
  List<InstansiModel> get instansiList => _instansiList;
  List<ChannelModel> get channelList => _channelList;

  String? get errorMessage => _errorMessage;

  // Submission response getters
  String? get successMessage => _successMessage;
  String? get noTicket => _noTicket;
  String? get tanggalKeluhan => _tanggalKeluhan;

  KategoriKeluhanModel? get selectedKategori => _selectedKategori;
  TopikKeluhanModel? get selectedTopik => _selectedTopik;
  WilayahModel? get selectedKecamatan => _selectedKecamatan;
  WilayahModel? get selectedKelurahan => _selectedKelurahan;
  InstansiModel? get selectedInstansi => _selectedInstansi;

  // OPD-specific getters
  ChannelModel? get selectedChannel => _selectedChannel;
  String? get selectedJenisKelamin => _selectedJenisKelamin;
  String? get socialMedia => _socialMedia;
  String? get tanggalPengaduan => _tanggalPengaduan;
  String? get namaWarga => _namaWarga;
  String? get noTelepon => _noTelepon;

  // Auto-populated getters
  String? get jenisTopik => _jenisTopik;
  List<InstansiModel> get instansiFiltered => _instansiFiltered;

  // Fetch kategori
  Future<void> fetchKategori(String tokenMedcen) async {
    _isLoadingKategori = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _kategoriList = await _apiService.getKategoriKeluhan(tokenMedcen);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error fetching kategori: $e');
    } finally {
      _isLoadingKategori = false;
      notifyListeners();
    }
  }

  // Fetch topik by kategori
  Future<void> fetchTopikByKategori(int kategoriId, String tokenMedcen) async {
    _isLoadingTopik = true;
    _errorMessage = null;
    _topikList.clear();
    _selectedTopik = null;
    notifyListeners();

    try {
      _topikList =
          await _apiService.getTopikByKategori(kategoriId, tokenMedcen);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error fetching topik: $e');
    } finally {
      _isLoadingTopik = false;
      notifyListeners();
    }
  }

  // Fetch kecamatan
  Future<void> fetchKecamatan(String bearerToken) async {
    _isLoadingKecamatan = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _kecamatanList = await _apiService.getKecamatan(bearerToken);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error fetching kecamatan: $e');
    } finally {
      _isLoadingKecamatan = false;
      notifyListeners();
    }
  }

  // Fetch kelurahan by kecamatan
  Future<void> fetchKelurahanByKecamatan(
      int kecamatanId, String bearerToken) async {
    _isLoadingKelurahan = true;
    _errorMessage = null;
    _kelurahanList.clear();
    _selectedKelurahan = null;
    notifyListeners();

    try {
      _kelurahanList =
          await _apiService.getKelurahanByKecamatan(kecamatanId, bearerToken);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error fetching kelurahan: $e');
    } finally {
      _isLoadingKelurahan = false;
      notifyListeners();
    }
  }

  // Fetch instansi
  Future<void> fetchInstansi() async {
    _isLoadingInstansi = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _instansiList = await _apiService.getInstansi();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error fetching instansi: $e');
    } finally {
      _isLoadingInstansi = false;
      notifyListeners();
    }
  }

  // Fetch channel list for OPD
  Future<void> fetchChannel() async {
    _isLoadingChannel = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _channelList = await _apiService.getChannelList();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('Error fetching channel: $e');
    } finally {
      _isLoadingChannel = false;
      notifyListeners();
    }
  }

  // Submit keluhan
  Future<bool> submitKeluhan({
    required String tokenMedcen,
    required String keluhan,
    required String alamat,
    required String latitude,
    required String longitude,
    required String fotoPath, // Foto sekarang wajib
  }) async {
    if (_selectedKategori == null ||
        _selectedTopik == null ||
        _selectedInstansi == null ||
        _selectedKecamatan == null ||
        _selectedKelurahan == null) {
      _errorMessage = 'Mohon lengkapi semua field yang diperlukan';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final submission = KeluhanSubmissionModel(
        keluhan: keluhan,
        kategoriId: _selectedKategori!.id,
        topikId: _selectedTopik!.id,
        instansiId: _selectedInstansi!.id,
        alamat: alamat,
        latitude: latitude,
        longitude: longitude,
        kecamatanId: _selectedKecamatan!.id,
        kelurahanId: _selectedKelurahan!.id,
        kecamatanMedcenId: _selectedKecamatan!.medcenId,
        kelurahanMedcenId: _selectedKelurahan!.medcenId,
        fotoPath: fotoPath,
        // OPD fields
        channelId: _selectedChannel?.id,
        jenisKelamin: _selectedJenisKelamin,
        socialMedia: _socialMedia,
        tanggalPengaduan: _tanggalPengaduan,
        namaWarga: _namaWarga,
        noTelepon: _noTelepon,
      );

      final response = await _apiService.submitKeluhan(
        tokenMedcen: tokenMedcen,
        keluhan: submission,
        fotoPath: fotoPath,
      );

      if (response.status) {
        // Store success data
        _successMessage = response.message;
        _noTicket = response.noTicket;
        _tanggalKeluhan = response.tanggalKeluhan;
        _errorMessage = null;

        // Reset form after successful submission
        clearSelections();
        return true;
      } else {
        _errorMessage = response.message;
        _successMessage = null;
        _noTicket = null;
        _tanggalKeluhan = null;
        return false;
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      debugPrint('Error submitting keluhan: $e');
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // Set selected kategori
  void setSelectedKategori(KategoriKeluhanModel kategori,
      {String? tokenMedcen}) {
    _selectedKategori = kategori;
    _selectedTopik = null;
    _topikList.clear();
    notifyListeners();

    // Fetch topik for selected kategori
    if (tokenMedcen != null) {
      fetchTopikByKategori(kategori.id, tokenMedcen);
    }
  }

  // Set selected topik
  void setSelectedTopik(TopikKeluhanModel topik) {
    _selectedTopik = topik;

    // Auto-populate jenis topik and filter instansi
    _jenisTopik = topik.jenisTopik;
    _instansiFiltered = List.from(topik.instansiList);

    // Auto-select first instansi if available
    if (_instansiFiltered.isNotEmpty) {
      _selectedInstansi = _instansiFiltered.first;
    } else {
      _selectedInstansi = null;
    }

    notifyListeners();
  }

  // Set selected kecamatan
  void setSelectedKecamatan(WilayahModel kecamatan, {String? bearerToken}) {
    _selectedKecamatan = kecamatan;
    _selectedKelurahan = null;
    _kelurahanList.clear();
    notifyListeners();

    // Fetch kelurahan for selected kecamatan
    if (bearerToken != null) {
      fetchKelurahanByKecamatan(kecamatan.id, bearerToken);
    }
  }

  // Set selected kelurahan
  void setSelectedKelurahan(WilayahModel kelurahan) {
    _selectedKelurahan = kelurahan;
    notifyListeners();
  }

  // Set selected instansi
  void setSelectedInstansi(InstansiModel instansi) {
    _selectedInstansi = instansi;
    notifyListeners();
  }

  // Clear all selections
  void clearSelections() {
    _selectedKategori = null;
    _selectedTopik = null;
    _selectedKecamatan = null;
    _selectedKelurahan = null;
    _selectedInstansi = null;

    // Clear OPD-specific fields
    _selectedChannel = null;
    _selectedJenisKelamin = null;
    _socialMedia = null;
    _tanggalPengaduan = null;
    _namaWarga = null;
    _noTelepon = null;

    _jenisTopik = null;
    _instansiFiltered.clear();
    _topikList.clear();
    _kelurahanList.clear();

    // Clear messages
    _errorMessage = null;
    _successMessage = null;
    _noTicket = null;
    _tanggalKeluhan = null;

    notifyListeners();
  }

  // Clear error message
  void clearErrorMessage() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear success data
  void clearSuccessData() {
    _successMessage = null;
    _noTicket = null;
    _tanggalKeluhan = null;
    notifyListeners();
  }

  // Initialize data
  Future<void> initializeData(String tokenMedcen, String bearerToken) async {
    await Future.wait([
      fetchKategori(tokenMedcen),
      fetchKecamatan(bearerToken),
    ]);
  }

  // Select methods
  void selectKategori(KategoriKeluhanModel? kategori, {String? tokenMedcen}) {
    _selectedKategori = kategori;
    _selectedTopik = null;
    _topikList.clear();

    if (kategori != null && tokenMedcen != null) {
      fetchTopikByKategori(kategori.id, tokenMedcen);
    }
    notifyListeners();
  }

  void selectTopik(TopikKeluhanModel? topik) {
    _selectedTopik = topik;

    // Auto-populate jenis topik and filter instansi
    if (topik != null) {
      _jenisTopik = topik.jenisTopik;
      _instansiFiltered = List.from(topik.instansiList);

      // Auto-select first instansi if available
      if (_instansiFiltered.isNotEmpty) {
        _selectedInstansi = _instansiFiltered.first;
      } else {
        _selectedInstansi = null;
      }
    } else {
      _jenisTopik = null;
      _instansiFiltered.clear();
      _selectedInstansi = null;
    }

    notifyListeners();
  }

  void selectKecamatan(WilayahModel? kecamatan, {String? bearerToken}) {
    debugPrint(
        '🏘️ Kecamatan selected: ${kecamatan?.nama} (medcen_id: ${kecamatan?.id})');

    _selectedKecamatan = kecamatan;
    _selectedKelurahan = null;
    _kelurahanList.clear();

    if (kecamatan != null && bearerToken != null) {
      debugPrint(
          '🏘️ Requesting kelurahan with kecamatan_medcen_id: ${kecamatan.id}');
      fetchKelurahanByKecamatan(kecamatan.id, bearerToken);
    }
    notifyListeners();
  }

  void selectKelurahan(WilayahModel? kelurahan) {
    _selectedKelurahan = kelurahan;
    notifyListeners();
  }

  void selectInstansi(InstansiModel? instansi) {
    _selectedInstansi = instansi;
    notifyListeners();
  }

  // OPD-specific selector methods
  void selectChannel(ChannelModel? channel) {
    _selectedChannel = channel;
    notifyListeners();
  }

  void selectJenisKelamin(String? jenisKelamin) {
    _selectedJenisKelamin = jenisKelamin;
    notifyListeners();
  }

  void setSocialMedia(String? socialMedia) {
    _socialMedia = socialMedia;
    notifyListeners();
  }

  void setTanggalPengaduan(String? tanggalPengaduan) {
    _tanggalPengaduan = tanggalPengaduan;
    notifyListeners();
  }

  void setNamaWarga(String? namaWarga) {
    _namaWarga = namaWarga;
    notifyListeners();
  }

  void setNoTelepon(String? noTelepon) {
    _noTelepon = noTelepon;
    notifyListeners();
  }

  // Reset all selections
  void resetSelections() {
    _selectedKategori = null;
    _selectedTopik = null;
    _selectedKecamatan = null;
    _selectedKelurahan = null;
    _selectedInstansi = null;

    // Reset OPD-specific fields
    _selectedChannel = null;
    _selectedJenisKelamin = null;
    _socialMedia = null;
    _tanggalPengaduan = null;
    _namaWarga = null;
    _noTelepon = null;

    _jenisTopik = null;
    _instansiFiltered.clear();
    _topikList.clear();
    _kelurahanList.clear();
    notifyListeners();
  }

  // Initialize data with OPD fields if needed
  Future<void> initializeDataWithOPD(String tokenMedcen, String bearerToken,
      {bool isOPD = false}) async {
    await Future.wait([
      fetchKategori(tokenMedcen),
      fetchKecamatan(bearerToken),
      if (isOPD) fetchChannel(),
    ]);
  }
}
