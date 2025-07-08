import 'package:flutter/material.dart';
import '../models/pengaduan_admin_model.dart';
import '../services/admin_api_service.dart';

class PengaduanAdminProvider with ChangeNotifier {
  final AdminApiService _apiService = AdminApiService();

  bool _isLoading = false;
  List<PengaduanAdminModel> _pengaduanList = [];
  String? _errorMessage;

  bool get isLoading => _isLoading;
  List<PengaduanAdminModel> get pengaduanList => _pengaduanList;
  String? get errorMessage => _errorMessage;

  Future<void> fetchPengaduan() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pengaduanList = await _apiService.getPengaduanWarga();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateStatusPengaduan(String id, String status, String catatan) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.updateStatusPengaduan(id, status, catatan);
      // Update status di list lokal
      int index = _pengaduanList.indexWhere((p) => p.id == id);
      if (index != -1) {
        _pengaduanList[index] = PengaduanAdminModel(
          id: _pengaduanList[index].id,
          judul: _pengaduanList[index].judul,
          deskripsi: _pengaduanList[index].deskripsi,
          status: status,
          kategori: _pengaduanList[index].kategori,
          namaWarga: _pengaduanList[index].namaWarga,
          nomorTelepon: _pengaduanList[index].nomorTelepon,
          alamat: _pengaduanList[index].alamat,
          tanggalPengaduan: _pengaduanList[index].tanggalPengaduan,
          fotoPath: _pengaduanList[index].fotoPath,
          catatan: catatan,
          tanggalTanggapi: DateTime.now(),
        );
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<PengaduanAdminModel> getPengaduanByStatus(String status) {
    return _pengaduanList.where((p) => p.status == status).toList();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
