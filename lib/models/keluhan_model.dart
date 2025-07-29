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
      name: json['name'] ?? '',
      keluhan: json['keluhan'] ?? '',
      tanggalKeluhan: json['tanggal_keluhan'] ?? '',
      kecamatan: json['kecamatan'] ?? '',
      kelurahan: json['kelurahan'] ?? '',
      instansi: json['instansi'] ?? '',
      instansiId: json['instansi_id'] ?? 0,
      topik: json['topik'] ?? '',
      kategori: json['kategori'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      userId: json['user_id'] ?? 0,
      nik: json['nik'] ?? '',
      namaAuthor: json['nama_author'] ?? '',
      namaWarga: json['nama_warga'] ?? '',
      namaNik: json['nama_nik'] is bool ? '' : (json['nama_nik'] ?? ''),
      alamatNik: json['alamat_nik'] is bool ? '' : (json['alamat_nik'] ?? ''),
      alamat: json['alamat'] is bool ? '' : (json['alamat'] ?? ''),
      jenisKelamin: json['jenis_kelamin'] ?? '',
      telepon: json['telepon'] ?? '',
      email: json['email'] ?? '',
      foto: json['foto'] ?? '',
      role: json['role'] ?? '',
      status: json['status'] ?? '',
      warna: json['warna'] ?? '#66BB6A',
    );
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
      switch (status.toUpperCase()) {
        case 'PROSES':
        case 'SEDANG DITINDAKLANJUTI':
        case 'DALAM PROSES':
          return Colors.orange; // Ubah ke orange untuk status proses
        case 'SELESAI':
          return Colors.green;
        case 'DITOLAK':
          return Colors.red;
        case 'PENDING':
        case 'MENUNGGU':
          return Colors.blue;
        default:
          // Gunakan warna dari API jika ada
          return Color(int.parse(warna.replaceFirst('#', '0xFF')));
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
      case 'SEDANG DITINDAKLANJUTI':
        return 'Sedang Ditindaklanjuti';
      case 'PENDING':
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
