import 'package:flutter/material.dart';

class KeluhanModel {
  final int id;
  final String name;
  final String keluhan;
  final String tanggalKeluhan;
  final String kecamatan;
  final String kelurahan;
  final String instansi;
  final int instansiId;
  final String topik;
  final String kategori;
  final String latitude;
  final String longitude;
  final int userId;
  final String nik;
  final String namaAuthor;
  final String namaWarga;
  final String namaNik;
  final String alamatNik;
  final String alamat;
  final String jenisKelamin;
  final String telepon;
  final String email;
  final String foto; // Field foto pengaduan
  final String role;
  final String status;
  final String warna;

  KeluhanModel({
    required this.id,
    required this.name,
    required this.keluhan,
    required this.tanggalKeluhan,
    required this.kecamatan,
    required this.kelurahan,
    required this.instansi,
    required this.instansiId,
    required this.topik,
    required this.kategori,
    required this.latitude,
    required this.longitude,
    required this.userId,
    required this.nik,
    required this.namaAuthor,
    required this.namaWarga,
    required this.namaNik,
    required this.alamatNik,
    required this.alamat,
    required this.jenisKelamin,
    required this.telepon,
    required this.email,
    required this.foto,
    required this.role,
    required this.status,
    required this.warna,
  });

  factory KeluhanModel.fromJson(Map<String, dynamic> json) {
    return KeluhanModel(
      id: json['id'] ?? 0,
      name: _convertToString(json['name']),
      keluhan: _convertToString(json['keluhan']),
      tanggalKeluhan: _convertToString(json['tanggal_keluhan']),
      kecamatan: _convertToString(json['kecamatan']),
      kelurahan: _convertToString(json['kelurahan']),
      instansi: _convertToString(json['instansi']),
      instansiId: json['instansi_id'] ?? 0,
      topik: _convertToString(json['topik']),
      kategori: _convertToString(json['kategori']),
      latitude: _convertToString(json['latitude']),
      longitude: _convertToString(json['longitude']),
      userId: json['user_id'] ?? 0,
      nik: _convertToString(json['nik']),
      namaAuthor: _convertToString(json['nama_author']),
      namaWarga: _convertToString(json['nama_warga']),
      namaNik: _convertToString(json['nama_nik']),
      alamatNik: _convertToString(json['alamat_nik']),
      alamat: _convertToString(json['alamat']),
      jenisKelamin: _convertToString(json['jenis_kelamin']),
      telepon: _convertToString(json['telepon']),
      email: _convertToString(json['email']),
      foto: _convertToString(json['foto']),
      role: _convertToString(json['role']),
      status: _convertToString(json['status']),
      warna: _convertToString(json['warna']) != ''
          ? _convertToString(json['warna'])
          : '#66BB6A',
    );
  }

  // Helper method untuk convert berbagai tipe data ke String
  static String _convertToString(dynamic value) {
    if (value == null) return '';
    if (value is bool) return '';
    if (value is String) return value;
    if (value is num) return value.toString();
    return value.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'keluhan': keluhan,
      'tanggal_keluhan': tanggalKeluhan,
      'kecamatan': kecamatan,
      'kelurahan': kelurahan,
      'instansi': instansi,
      'instansi_id': instansiId,
      'topik': topik,
      'kategori': kategori,
      'latitude': latitude,
      'longitude': longitude,
      'user_id': userId,
      'nik': nik,
      'nama_author': namaAuthor,
      'nama_warga': namaWarga,
      'nama_nik': namaNik,
      'alamat_nik': alamatNik,
      'alamat': alamat,
      'jenis_kelamin': jenisKelamin,
      'telepon': telepon,
      'email': email,
      'role': role,
      'status': status,
      'warna': warna,
    };
  }

  // Helper untuk mengkonversi warna hex ke Color
  Color get statusColor {
    try {
      // Override untuk status tertentu
      switch (status.toLowerCase()) {
        case 'ditunda':
          return const Color(0xFFFF8C00);
        case 'selesai':
          return const Color(0xFF28A745);
        case 'ditolak':
          return const Color(0xFFDC3545);
        default:
          return const Color(0xFF6C757D);
      }
    } catch (e) {
      return Colors.orange; // Default orange color untuk status proses
    }
  }

  // Helper untuk status yang lebih readable
  String get statusText {
    switch (status.toUpperCase()) {
      case 'SELESAI':
        return 'Selesai';
      case 'PROSES':
        return 'Diproses';
      case 'SEDANG DITINDAKLANJUTI':
        return 'Sedang Ditindaklanjuti';
      case 'SUDAH DITINDAKLANJUTI':
        return 'Sudah Ditindaklanjuti';
      case 'BELUM DITANGGAPI':
        return 'Belum Ditanggapi';
      case 'DITUNDA':
        return 'Ditunda';
      case 'MENUNGGU':
        return 'Menunggu';
      case 'DITOLAK':
        return 'Ditolak';
      default:
        return status;
    }
  }

  // Helper untuk format tanggal
  String get formattedDate {
    try {
      // Assuming format is "dd-MM-yyyy HH:mm"
      final parts = tanggalKeluhan.split(' ');
      if (parts.length >= 2) {
        final datePart = parts[0];
        final timePart = parts[1];
        return '$datePart\n$timePart';
      }
      return tanggalKeluhan;
    } catch (e) {
      return tanggalKeluhan;
    }
  }

  // Helper method untuk mendapatkan display text role
  String getRoleDisplayText() {
    switch (role.toLowerCase()) {
      case 'warga':
        return 'Warga';
      case 'instansi':
        return 'OPD';
      default:
        return 'Warga';
    }
  }

  // Helper method untuk mendapatkan warna role
  Color getRoleColor() {
    switch (role.toLowerCase()) {
      case 'warga':
        return Colors.blue;
      case 'instansi':
        return Colors.green;
      default:
        return Colors.blue;
    }
  }
}

class KeluhanResponse {
  final bool status;
  final List<KeluhanModel> result;
  final String? message;

  KeluhanResponse({
    required this.status,
    required this.result,
    this.message,
  });

  factory KeluhanResponse.fromJson(Map<String, dynamic> json) {
    return KeluhanResponse(
      status: json['status'] ?? false,
      result: json['result'] != null
          ? (json['result'] as List)
              .map((item) => KeluhanModel.fromJson(item))
              .toList()
          : [],
      message: json['message'],
    );
  }
}
