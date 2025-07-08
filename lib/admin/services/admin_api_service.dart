import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/pengaduan_admin_model.dart';

class AdminApiService {
  static const String _baseUrl = 'https://your-api-url.com';

  Future<List<PengaduanAdminModel>> getPengaduanWarga() async {
    try {
      // Dummy data untuk testing
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
      
      return [
        PengaduanAdminModel(
          id: '1',
          judul: 'Jalan Rusak di Jl. Merdeka',
          deskripsi: 'Jalan berlubang besar di depan SD Negeri 1, sangat berbahaya untuk kendaraan',
          status: 'pending',
          kategori: 'Infrastruktur',
          namaWarga: 'Budi Santoso',
          nomorTelepon: '081234567890',
          alamat: 'Jl. Merdeka No. 15, Surabaya',
          tanggalPengaduan: DateTime.now().subtract(const Duration(days: 2)),
        ),
        PengaduanAdminModel(
          id: '2',
          judul: 'Lampu Jalan Mati',
          deskripsi: 'Lampu jalan di Jl. Pahlawan sudah mati selama 1 minggu, area menjadi gelap di malam hari',
          status: 'proses',
          kategori: 'Listrik',
          namaWarga: 'Siti Aminah',
          nomorTelepon: '082345678901',
          alamat: 'Jl. Pahlawan No. 22, Surabaya',
          tanggalPengaduan: DateTime.now().subtract(const Duration(days: 5)),
          catatan: 'Sedang diproses oleh dinas terkait',
          tanggalTanggapi: DateTime.now().subtract(const Duration(days: 3)),
        ),
        PengaduanAdminModel(
          id: '3',
          judul: 'Sampah Menumpuk',
          deskripsi: 'Sampah di TPS Jl. Raya sudah menumpuk tinggi dan menimbulkan bau tidak sedap',
          status: 'selesai',
          kategori: 'Kebersihan',
          namaWarga: 'Ahmad Hidayat',
          nomorTelepon: '083456789012',
          alamat: 'Jl. Raya No. 33, Surabaya',
          tanggalPengaduan: DateTime.now().subtract(const Duration(days: 7)),
          catatan: 'Sampah sudah dibersihkan oleh petugas kebersihan',
          tanggalTanggapi: DateTime.now().subtract(const Duration(days: 1)),
        ),
        PengaduanAdminModel(
          id: '4',
          judul: 'Drainase Tersumbat',
          deskripsi: 'Saluran air di Jl. Kenanga tersumbat sampah, menyebabkan banjir saat hujan',
          status: 'pending',
          kategori: 'Infrastruktur',
          namaWarga: 'Dewi Lestari',
          nomorTelepon: '084567890123',
          alamat: 'Jl. Kenanga No. 45, Surabaya',
          tanggalPengaduan: DateTime.now().subtract(const Duration(hours: 12)),
        ),
        PengaduanAdminModel(
          id: '5',
          judul: 'Pohon Tumbang',
          deskripsi: 'Pohon besar tumbang menghalangi jalan di Jl. Melati setelah hujan deras kemarin',
          status: 'ditolak',
          kategori: 'Lingkungan',
          namaWarga: 'Eko Prasetyo',
          nomorTelepon: '085678901234',
          alamat: 'Jl. Melati No. 67, Surabaya',
          tanggalPengaduan: DateTime.now().subtract(const Duration(days: 10)),
          catatan: 'Sudah ditangani oleh pihak swasta pemilik pohon',
          tanggalTanggapi: DateTime.now().subtract(const Duration(days: 8)),
        ),
      ];

      /*
      // Original API call - uncomment when API is ready
      final response = await http.get(
        Uri.parse('$_baseUrl/admin/pengaduan'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => PengaduanAdminModel.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load pengaduan');
      }
      */
    } catch (e) {
      throw Exception('Error loading pengaduan: $e');
    }
  }

  Future<void> updateStatusPengaduan(String id, String status, String catatan) async {
    try {
      // Dummy implementation for testing
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
      
      // Simulate success response
      debugPrint('Updating pengaduan $id to status: $status with note: $catatan');
      
      /*
      // Original API call - uncomment when API is ready
      final response = await http.put(
        Uri.parse('$_baseUrl/admin/pengaduan/$id/status'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'status': status,
          'catatan': catatan,
          'tanggal_tanggapi': DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to update status');
      }
      */
    } catch (e) {
      throw Exception('Error updating status: $e');
    }
  }

  Future<PengaduanAdminModel> getPengaduanDetail(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/admin/pengaduan/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return PengaduanAdminModel.fromJson(data);
      } else {
        throw Exception('Failed to load pengaduan detail');
      }
    } catch (e) {
      throw Exception('Error loading pengaduan detail: $e');
    }
  }

  Future<Map<String, int>> getStatistikPengaduan() async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/admin/statistik/pengaduan'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return {
          'total': data['total'] ?? 0,
          'pending': data['pending'] ?? 0,
          'proses': data['proses'] ?? 0,
          'selesai': data['selesai'] ?? 0,
          'ditolak': data['ditolak'] ?? 0,
        };
      } else {
        throw Exception('Failed to load statistik');
      }
    } catch (e) {
      throw Exception('Error loading statistik: $e');
    }
  }
}
