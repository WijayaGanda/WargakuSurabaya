import 'package:flutter/material.dart';
import '../models/keluhan_model.dart';
import '../models/keluhan_detail_model.dart';
import '../models/tanggapan_model.dart';
import '../services/api_service.dart';
import 'notification_provider.dart';

class KeluhanProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isLoading = false;
  List<KeluhanModel> _keluhanList = [];
  List<KeluhanModel> _filteredKeluhanList = [];
  String? _errorMessage;

  // Detail keluhan variables
  bool _isDetailLoading = false;
  KeluhanDetailModel? _keluhanDetail;
  String? _detailErrorMessage;

  // Tanggapan variables
  bool _isTanggapanLoading = false;
  List<TanggapanModel> _tanggapanList = [];
  String? _tanggapanErrorMessage;
  int _previousMessageCount = 0;
  bool _hasNewMessages = false;
  bool _hasTanggapanLoaded =
      false; // Track if tanggapan has been loaded at least once

  // Send balas chat
  bool _isSendingMessage = false;
  bool get isSendingMessage => _isSendingMessage;
  bool get hasNewMessages => _hasNewMessages;
  bool get hasTanggapanLoaded => _hasTanggapanLoaded;

  // Delete keluhan variables
  bool _isDeletingKeluhan = false;
  bool get isDeletingKeluhan => _isDeletingKeluhan;

  // Complete keluhan variables
  bool _isCompletingKeluhan = false;
  bool get isCompletingKeluhan => _isCompletingKeluhan;

  // Filter variables
  String _keyword = '';
  String _nomorTiket = '';
  String _selectedKecamatan = '';
  String _selectedKelurahan = '';
  String _selectedStatus = '';
  String _selectedKategori = '';
  String _selectedTopik = '';
  String _selectedRole = ''; // Tambah filter role
  DateTime? _startDate;
  DateTime? _endDate;

  // Getters
  bool get isLoading => _isLoading;
  List<KeluhanModel> get keluhanList =>
      _filteredKeluhanList.isNotEmpty || _hasActiveFilter
          ? _filteredKeluhanList
          : _keluhanList;
  String? get errorMessage => _errorMessage;

  // Detail keluhan getters
  bool get isDetailLoading => _isDetailLoading;
  KeluhanDetailModel? get keluhanDetail => _keluhanDetail;
  String? get detailErrorMessage => _detailErrorMessage;

  // Tanggapan getters
  bool get isTanggapanLoading => _isTanggapanLoading;
  List<TanggapanModel> get tanggapanList => _tanggapanList;
  String? get tanggapanErrorMessage => _tanggapanErrorMessage;

  // Filter getters
  String get keyword => _keyword;
  String get nomorTiket => _nomorTiket;
  String get selectedKecamatan => _selectedKecamatan;
  String get selectedKelurahan => _selectedKelurahan;
  String get selectedStatus => _selectedStatus;
  String get selectedKategori => _selectedKategori;
  String get selectedTopik => _selectedTopik;
  String get selectedRole => _selectedRole; // Tambah getter role
  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;

  bool get _hasActiveFilter =>
      _keyword.isNotEmpty ||
      _nomorTiket.isNotEmpty ||
      _selectedKecamatan.isNotEmpty ||
      _selectedKelurahan.isNotEmpty ||
      _selectedStatus.isNotEmpty ||
      _selectedKategori.isNotEmpty ||
      _selectedTopik.isNotEmpty ||
      _selectedRole.isNotEmpty || // Tambah check role filter
      _startDate != null ||
      _endDate != null;

  // Fetch keluhan history
  Future<void> fetchKeluhanHistory(String tokenMedcen) async {
    _isLoading = true;
    _errorMessage = null;

    // Clear previous detail and tanggapan data when refreshing
    _keluhanDetail = null;
    _detailErrorMessage = null;
    _tanggapanList = [];
    _tanggapanErrorMessage = null;
    _hasNewMessages = false;
    _previousMessageCount = 0;
    _hasTanggapanLoaded = false;

    notifyListeners();

    try {
      final response = await _apiService.getKeluhanHistory(tokenMedcen);

      if (response.status) {
        _keluhanList = response.result;
        // Sort by date (newest first) using proper date parsing
        _keluhanList.sort((a, b) {
          final dateA = _parseDateTime(a.tanggalKeluhan);
          final dateB = _parseDateTime(b.tanggalKeluhan);
          return dateB.compareTo(dateA); // newest first
        });

        // Apply current filter after fetching new data
        _applyFilter();
      } else {
        _errorMessage = response.message ?? 'Gagal memuat riwayat keluhan';
      }
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      debugPrint('Error fetching keluhan history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch tanggapan for specific keluhan
  Future<void> fetchTanggapan(String tokenMedcen, int keluhanId) async {
    _isTanggapanLoading = true;
    _tanggapanErrorMessage = null;
    notifyListeners();

    try {
      final response =
          await _apiService.getTanggapanChat(tokenMedcen, keluhanId);

      if (response.status) {
        _tanggapanList = response.result;
      } else {
        _tanggapanErrorMessage = response.message ?? 'Gagal memuat tanggapan';
      }
    } catch (e) {
      _tanggapanErrorMessage = 'Terjadi kesalahan: ${e.toString()}';
      debugPrint('Error fetching tanggapan: $e');
    } finally {
      _isTanggapanLoading = false;
      notifyListeners();
    }
  }

  // Fetch tanggapan chat
  Future<void> fetchTanggapanChat(String tokenMedcen, int keluhanId) async {
    _isTanggapanLoading = true;
    _tanggapanErrorMessage = null;
    notifyListeners();

    try {
      final response =
          await _apiService.getTanggapanChat(tokenMedcen, keluhanId);

      if (response.status) {
        final newMessageCount = response.result.length;

        // Check for new messages (only after first load)
        if (_previousMessageCount > 0 &&
            newMessageCount > _previousMessageCount) {
          _hasNewMessages = true;
          debugPrint(
              'New messages detected! Old: $_previousMessageCount, New: $newMessageCount');
        } else {
          _hasNewMessages = false;
        }

        _previousMessageCount = newMessageCount;
        _tanggapanList = response.result;
        _hasTanggapanLoaded = true; // Mark as loaded
        debugPrint('Fetched ${_tanggapanList.length} tanggapan messages');

        // Debug print untuk setiap tanggapan
        for (int i = 0; i < _tanggapanList.length; i++) {
          final tanggapan = _tanggapanList[i];
          debugPrint(
              'Tanggapan $i: ${tanggapan.tanggapan} - User: ${tanggapan.user} - Instansi: ${tanggapan.instansi} - Tanggal: ${tanggapan.tanggalTanggapan}');
        }

        // Sort by tanggal_tanggapan (newest last for chat-like display)
        _tanggapanList.sort((a, b) {
          try {
            // Parse tanggal format: "dd-MM-yyyy HH:mm"
            DateTime dateA = _parseDateTime(a.tanggalTanggapan);
            DateTime dateB = _parseDateTime(b.tanggalTanggapan);

            // Sort ascending (oldest first, newest last)
            int comparison = dateA.compareTo(dateB);
            debugPrint(
                'Comparing ${a.tanggalTanggapan} vs ${b.tanggalTanggapan} = $comparison');
            return comparison;
          } catch (e) {
            debugPrint('Error parsing date for sorting: $e');
            // Fallback to string comparison
            return a.tanggalTanggapan.compareTo(b.tanggalTanggapan);
          }
        });

        debugPrint(
            'After sorting: ${_tanggapanList.length} messages ordered by date');
        for (int i = 0; i < _tanggapanList.length; i++) {
          final tanggapan = _tanggapanList[i];
          final preview = tanggapan.tanggapan.length > 20
              ? '${tanggapan.tanggapan.substring(0, 20)}...'
              : tanggapan.tanggapan;
          debugPrint('Sorted $i: ${tanggapan.tanggalTanggapan} - $preview');
        }
      } else {
        _tanggapanErrorMessage = response.message ?? 'Gagal memuat tanggapan';
        _hasTanggapanLoaded =
            true; // Mark as loaded even if failed, to prevent infinite retries
      }
    } catch (e) {
      _tanggapanErrorMessage = 'Terjadi kesalahan: ${e.toString()}';
      _hasTanggapanLoaded =
          true; // Mark as loaded even if error, to prevent infinite retries
      debugPrint('Error fetching tanggapan: $e');
    } finally {
      _isTanggapanLoading = false;
      notifyListeners();
    }
  }

  // Fetch detail keluhan
  Future<void> fetchKeluhanDetail(String tokenMedcen, int keluhanId) async {
    _isDetailLoading = true;
    _detailErrorMessage = null;

    // Clear previous tanggapan data when loading new detail
    clearTanggapan();

    notifyListeners();

    try {
      final response =
          await _apiService.getKeluhanDetail(tokenMedcen, keluhanId);

      if (response.status) {
        _keluhanDetail = response.result;
      } else {
        _detailErrorMessage = response.message ?? 'Gagal memuat detail keluhan';
      }
    } catch (e) {
      _detailErrorMessage = 'Terjadi kesalahan: ${e.toString()}';
      debugPrint('Error fetching detail keluhan: $e');
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  // Send balas chat
  Future<bool> sendBalasChat({
    required String tokenMedcen,
    required String tanggapan,
    required int keluhanId,
    String? fotoPath,
    String? accessToken, // Token for wargaku API
    NotificationProvider? notificationProvider,
    String? opdName, // Name of OPD sending the reply
  }) async {
    debugPrint(
        'Starting sendBalasChat: tanggapan="$tanggapan", keluhanId=$keluhanId, fotoPath=$fotoPath');

    _isSendingMessage = true;
    notifyListeners();

    try {
      final response = await _apiService.balasKeluhan(
        tokenMedcen: tokenMedcen,
        tanggapan: tanggapan,
        keluhanId: keluhanId,
        fotoPath: fotoPath,
      );

      debugPrint('API balasKeluhan response: $response');

      if (response['success'] == true) {
        debugPrint('Message sent successfully, refreshing tanggapan list');

        // Refresh tanggapan list after sending message
        await fetchTanggapanChat(tokenMedcen, keluhanId);

        // Send notification to user if we have the required data
        if (accessToken != null &&
            notificationProvider != null &&
            _keluhanDetail != null &&
            _keluhanDetail!.nik.isNotEmpty) {
          debugPrint(
              '🔔 Sending notification to user with NIK: ${_keluhanDetail!.nik}');

          // Send notification in background (don't await to avoid blocking UI)
          notificationProvider
              .notifyUserAboutOpdReply(
            accessToken: accessToken,
            userNik: _keluhanDetail!.nik,
            keluhanId: keluhanId,
            nomorTiket: _keluhanDetail!.name, // Nomor tiket dari field name
            pesanBalasan: tanggapan, // Isi pesan balasan yang baru dikirim
            opdName: opdName ?? 'OPD',
          )
              .then((success) {
            if (success) {
              debugPrint('✅ Notification sent successfully to user');
            } else {
              debugPrint(
                  '❌ Failed to send notification to user: ${notificationProvider.lastNotificationError}');
            }
          }).catchError((error) {
            debugPrint('❌ Error sending notification: $error');
          });
        } else {
          debugPrint('⚠️ Cannot send notification - missing required data:');
          debugPrint('   - accessToken: ${accessToken != null ? "✓" : "✗"}');
          debugPrint(
              '   - notificationProvider: ${notificationProvider != null ? "✓" : "✗"}');
          debugPrint(
              '   - keluhanDetail: ${_keluhanDetail != null ? "✓" : "✗"}');
          debugPrint('   - NIK: ${_keluhanDetail?.nik ?? "null"}');
        }

        return true;
      } else {
        debugPrint('Message failed: ${response['message']}');
        _tanggapanErrorMessage = response['message'] ?? 'Gagal mengirim pesan';
        return false;
      }
    } catch (e) {
      debugPrint('Exception in sendBalasChat: $e');
      _tanggapanErrorMessage = 'Terjadi kesalahan: ${e.toString()}';
      debugPrint('Error sending balas chat: $e');
      return false;
    } finally {
      _isSendingMessage = false;
      notifyListeners();
    }
  }

  // Delete keluhan
  Future<bool> deleteKeluhan({
    required String tokenMedcen,
    required int keluhanId,
  }) async {
    debugPrint('Starting deleteKeluhan: keluhanId=$keluhanId');

    _isDeletingKeluhan = true;
    notifyListeners();

    try {
      final response = await _apiService.hapusKeluhan(
        tokenMedcen: tokenMedcen,
        keluhanId: keluhanId,
      );

      debugPrint('API hapusKeluhan response: $response');

      if (response['success'] == true) {
        debugPrint('Keluhan deleted successfully, refreshing list');
        // Refresh keluhan list after successful delete
        await fetchKeluhanHistory(tokenMedcen);
        return true;
      } else {
        debugPrint('Delete failed: ${response['message']}');
        _errorMessage = response['message'] ?? 'Gagal menghapus keluhan';
        return false;
      }
    } catch (e) {
      debugPrint('Exception in deleteKeluhan: $e');
      _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      debugPrint('Error deleting keluhan: $e');
      return false;
    } finally {
      _isDeletingKeluhan = false;
      notifyListeners();
    }
  }

  // Complete keluhan
  Future<bool> completeKeluhan({
    required String tokenMedcen,
    required int keluhanId,
  }) async {
    debugPrint('Starting completeKeluhan: keluhanId=$keluhanId');

    _isCompletingKeluhan = true;
    notifyListeners();

    try {
      final response = await _apiService.selesaikanKeluhan(
        tokenMedcen: tokenMedcen,
        keluhanId: keluhanId,
      );

      debugPrint('API selesaikanKeluhan response: $response');

      if (response['success'] == true) {
        debugPrint('Keluhan completed successfully, refreshing list');
        // Refresh keluhan list after successful completion
        await fetchKeluhanHistory(tokenMedcen);
        return true;
      } else {
        debugPrint('Complete failed: ${response['message']}');
        _errorMessage = response['message'] ?? 'Gagal menyelesaikan keluhan';
        return false;
      }
    } catch (e) {
      debugPrint('Exception in completeKeluhan: $e');
      _errorMessage = 'Terjadi kesalahan: ${e.toString()}';
      debugPrint('Error completing keluhan: $e');
      return false;
    } finally {
      _isCompletingKeluhan = false;
      notifyListeners();
    }
  }

  // Check if keluhan can be deleted (status BELUM DITANGGAPI and user is the owner)
  bool canDeleteKeluhan(String status, int keluhanUserId, int? userUidMedcen) {
    // Status harus BELUM DITANGGAPI
    bool statusAllowed = status.toUpperCase() == 'BELUM DITANGGAPI';

    // uid_medcen dari user yang login harus sama dengan user_id dari keluhan
    bool isOwner = userUidMedcen != null && userUidMedcen == keluhanUserId;

    return statusAllowed && isOwner;
  }

  // Check if keluhan can be completed (status SUDAH DITINDAKLANJUTI)
  bool canCompleteKeluhan(String status) {
    return status.toUpperCase() == 'SUDAH DITINDAKLANJUTI';
  }

  // Apply filters
  void applyFilter({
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
  }) {
    _keyword = keyword ?? '';
    _nomorTiket = nomorTiket ?? '';
    _selectedKecamatan = kecamatan ?? '';
    _selectedKelurahan = kelurahan ?? '';
    _selectedStatus = status ?? '';
    _selectedKategori = kategori ?? '';
    _selectedTopik = topik ?? '';
    _selectedRole = role ?? ''; // Set role filter
    _startDate = startDate;
    _endDate = endDate;

    _applyFilter();
    notifyListeners();
  }

  void _applyFilter() {
    _filteredKeluhanList = _keluhanList.where((keluhan) {
      // Keyword filter (search in name and keluhan content)
      if (_keyword.isNotEmpty) {
        final searchText = _keyword.toLowerCase();
        if (!keluhan.name.toLowerCase().contains(searchText) &&
            !keluhan.keluhan.toLowerCase().contains(searchText)) {
          return false;
        }
      }

      // Nomor tiket filter (search in both ID and name field)
      if (_nomorTiket.isNotEmpty) {
        final searchTicket = _nomorTiket.toLowerCase();
        if (!keluhan.id.toString().contains(_nomorTiket) &&
            !keluhan.name.toLowerCase().contains(searchTicket)) {
          return false;
        }
      }

      // Kecamatan filter
      if (_selectedKecamatan.isNotEmpty) {
        if (keluhan.kecamatan != _selectedKecamatan) {
          return false;
        }
      }

      // Kelurahan filter
      if (_selectedKelurahan.isNotEmpty) {
        if (keluhan.kelurahan != _selectedKelurahan) {
          return false;
        }
      }

      // Status filter
      if (_selectedStatus.isNotEmpty) {
        if (keluhan.status.toLowerCase() != _selectedStatus.toLowerCase()) {
          return false;
        }
      }

      // Kategori filter
      if (_selectedKategori.isNotEmpty) {
        if (keluhan.kategori != _selectedKategori) {
          return false;
        }
      }

      // Topik filter
      if (_selectedTopik.isNotEmpty) {
        if (keluhan.topik != _selectedTopik) {
          return false;
        }
      }

      // Role filter - untuk membedakan pengaduan Warga vs OPD
      if (_selectedRole.isNotEmpty) {
        if (_selectedRole.toLowerCase() == 'warga') {
          // Filter pengaduan dari warga (role: warga)
          if (keluhan.role.toLowerCase() != 'warga') {
            return false;
          }
        } else if (_selectedRole.toLowerCase() == 'opd') {
          // Filter pengaduan dari OPD (role: instansi)
          if (keluhan.role.toLowerCase() != 'instansi') {
            return false;
          }
        }
      }

      // Date range filter
      if (_startDate != null || _endDate != null) {
        try {
          // Parse tanggal keluhan (assuming format: "dd-MM-yyyy HH:mm")
          final dateStr =
              keluhan.tanggalKeluhan.split(' ')[0]; // Get date part only
          final dateParts = dateStr.split('-');
          if (dateParts.length == 3) {
            final keluhanDate = DateTime(
              int.parse(dateParts[2]), // year
              int.parse(dateParts[1]), // month
              int.parse(dateParts[0]), // day
            );

            if (_startDate != null && keluhanDate.isBefore(_startDate!)) {
              return false;
            }

            if (_endDate != null && keluhanDate.isAfter(_endDate!)) {
              return false;
            }
          }
        } catch (e) {
          debugPrint('Error parsing date: ${keluhan.tanggalKeluhan}');
        }
      }

      return true;
    }).toList();

    // Sort filtered results by date (newest first)
    _filteredKeluhanList.sort((a, b) {
      final dateA = _parseDateTime(a.tanggalKeluhan);
      final dateB = _parseDateTime(b.tanggalKeluhan);
      return dateB.compareTo(dateA); // newest first
    });
  }

  // Clear all filters
  void clearFilters() {
    _keyword = '';
    _nomorTiket = '';
    _selectedKecamatan = '';
    _selectedKelurahan = '';
    _selectedStatus = '';
    _selectedKategori = '';
    _selectedTopik = '';
    _selectedRole = ''; // Clear role filter
    _startDate = null;
    _endDate = null;
    _filteredKeluhanList = [];
    notifyListeners();
  }

  // Get unique values for filter dropdowns
  List<String> get availableKecamatan {
    return _keluhanList
        .map((keluhan) => keluhan.kecamatan)
        .where((kecamatan) => kecamatan.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> get availableKelurahan {
    return _keluhanList
        .map((keluhan) => keluhan.kelurahan)
        .where((kelurahan) => kelurahan.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> get availableStatus {
    return _keluhanList
        .map((keluhan) => keluhan.status)
        .where((status) => status.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> get availableKategori {
    return _keluhanList
        .map((keluhan) => keluhan.kategori)
        .where((kategori) => kategori.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  List<String> get availableTopik {
    return _keluhanList
        .map((keluhan) => keluhan.topik)
        .where((topik) => topik.isNotEmpty)
        .toSet()
        .toList()
      ..sort();
  }

  // Get count keluhan berdasarkan role
  int get totalKeluhanCount => _keluhanList.length;

  int get wargaKeluhanCount {
    return _keluhanList
        .where((keluhan) => keluhan.role.toLowerCase() == 'warga')
        .length;
  }

  int get opdKeluhanCount {
    return _keluhanList
        .where((keluhan) => keluhan.role.toLowerCase() == 'instansi')
        .length;
  }

  // Get date range from user's keluhan data
  DateTimeRange? get availableDateRange {
    if (_keluhanList.isEmpty) return null;

    DateTime? earliest;
    DateTime? latest;

    for (final keluhan in _keluhanList) {
      try {
        final dateStr = keluhan.tanggalKeluhan.split(' ')[0];
        final dateParts = dateStr.split('-');
        if (dateParts.length == 3) {
          final date = DateTime(
            int.parse(dateParts[2]),
            int.parse(dateParts[1]),
            int.parse(dateParts[0]),
          );

          if (earliest == null || date.isBefore(earliest)) {
            earliest = date;
          }
          if (latest == null || date.isAfter(latest)) {
            latest = date;
          }
        }
      } catch (e) {
        debugPrint('Error parsing date: ${keluhan.tanggalKeluhan}');
      }
    }

    if (earliest != null && latest != null) {
      return DateTimeRange(start: earliest, end: latest);
    }
    return null;
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Clear all data
  void clearData() {
    _keluhanList = [];
    _filteredKeluhanList = [];
    _errorMessage = null;
    clearFilters();
    _keluhanDetail = null;
    _detailErrorMessage = null;
    notifyListeners();
  }

  // Clear detail keluhan data
  void clearKeluhanDetail() {
    _keluhanDetail = null;
    _detailErrorMessage = null;
    notifyListeners();
  }

  // Clear tanggapan data
  void clearTanggapan() {
    _tanggapanList = [];
    _tanggapanErrorMessage = null;
    _previousMessageCount = 0; // Reset message count tracking
    _hasNewMessages = false; // Reset new messages flag
    _hasTanggapanLoaded = false; // Reset loaded flag
    notifyListeners();
  }

  // Clear new messages notification
  void clearNewMessagesNotification() {
    _hasNewMessages = false;
    notifyListeners();
  }

  // Get keluhan by status (from filtered or original list)
  List<KeluhanModel> getKeluhanByStatus(String status) {
    final sourceList = _hasActiveFilter ? _filteredKeluhanList : _keluhanList;

    return sourceList.where((keluhan) {
      final keluhanStatus = keluhan.status.toLowerCase();
      final targetStatus = status.toLowerCase();

      // Handle special cases for status mapping
      if (targetStatus == 'masuk') {
        // Tab "Masuk" untuk status keluhan "Belum Ditanggapi"
        return keluhanStatus == 'belum ditanggapi';
      } else if (targetStatus == 'proses') {
        // Tab "Proses" gabungan: Sedang Ditanggapi, Sudah Ditanggapi, Ditunda
        return keluhanStatus == 'sedang ditanggapi' ||
            keluhanStatus == 'sudah ditanggapi' ||
            keluhanStatus == 'ditunda' ||
            keluhanStatus == 'sedang ditindaklanjuti' ||
            keluhanStatus == 'proses' ||
            keluhanStatus == 'dalam proses' ||
            keluhanStatus == 'sudah ditindaklanjuti' ||
            keluhanStatus == 'diproses';
      }

      // For other statuses (selesai, ditolak), use exact match
      return keluhanStatus == targetStatus;
    }).toList();
  }

  // Get keluhan for "Semua" tab (exclude those that belong to specific status tabs)
  List<KeluhanModel> getKeluhanForSemuaTab() {
    final sourceList = _hasActiveFilter ? _filteredKeluhanList : _keluhanList;

    return sourceList.where((keluhan) {
      final keluhanStatus = keluhan.status.toLowerCase();

      // Exclude statuses that belong to specific tabs
      final excludedStatuses = [
        // Masuk tab
        'belum ditanggapi',
        // Proses tab
        'sedang ditanggapi',
        'sudah ditanggapi',
        'ditunda',
        'sedang ditindaklanjuti',
        'sudah ditindaklanjuti',
        'proses',
        'dalam proses',
        'diproses',
        // Selesai tab
        'selesai',
        // Ditolak tab
        'ditolak'
      ];

      return !excludedStatuses.contains(keluhanStatus);
    }).toList();
  }

  // Get statistics (from filtered or original list)
  Map<String, int> getStatistics() {
    final sourceList = _hasActiveFilter ? _filteredKeluhanList : _keluhanList;
    final stats = <String, int>{};
    for (final keluhan in sourceList) {
      final status = keluhan.status.toLowerCase();
      stats[status] = (stats[status] ?? 0) + 1;
    }
    return stats;
  }

  // Check if there are active filters
  bool get hasActiveFilters => _hasActiveFilter;

  // Get filter summary text
  String get filterSummary {
    List<String> filters = [];

    if (_keyword.isNotEmpty) filters.add('Kata kunci: "$_keyword"');
    if (_nomorTiket.isNotEmpty) filters.add('Tiket: $_nomorTiket');
    if (_selectedStatus.isNotEmpty) filters.add('Status: $_selectedStatus');
    if (_selectedKategori.isNotEmpty) {
      filters.add('Kategori: $_selectedKategori');
    }
    if (_selectedTopik.isNotEmpty) filters.add('Topik: $_selectedTopik');
    if (_selectedKecamatan.isNotEmpty) {
      filters.add('Kecamatan: $_selectedKecamatan');
    }
    if (_selectedKelurahan.isNotEmpty) {
      filters.add('Kelurahan: $_selectedKelurahan');
    }
    if (_startDate != null && _endDate != null) {
      filters.add(
          'Periode: ${_formatDate(_startDate!)} - ${_formatDate(_endDate!)}');
    } else if (_startDate != null) {
      filters.add('Dari: ${_formatDate(_startDate!)}');
    } else if (_endDate != null) {
      filters.add('Sampai: ${_formatDate(_endDate!)}');
    }

    return filters.join(', ');
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  // Helper method untuk parsing tanggal dari format "dd-MM-yyyy HH:mm"
  DateTime _parseDateTime(String dateTimeString) {
    try {
      // Format: "dd-MM-yyyy HH:mm"
      final parts = dateTimeString.trim().split(' ');
      if (parts.length < 2) {
        throw FormatException('Invalid datetime format: $dateTimeString');
      }

      final datePart = parts[0]; // "dd-MM-yyyy"
      final timePart = parts[1]; // "HH:mm"

      final dateParts = datePart.split('-');
      final timeParts = timePart.split(':');

      if (dateParts.length != 3 || timeParts.length != 2) {
        throw FormatException('Invalid datetime format: $dateTimeString');
      }

      final day = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final year = int.parse(dateParts[2]);
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);

      return DateTime(year, month, day, hour, minute);
    } catch (e) {
      debugPrint('Error parsing datetime "$dateTimeString": $e');
      // Fallback: return current time to avoid crash
      return DateTime.now();
    }
  }
}
