import 'package:flutter/material.dart';

class KeluhanDetailModel {
  final int id;
  final String name;
  final String keluhan;
  final String channel;
  final String tanggalKeluhan;
  final String tanggalSelesai;
  final int waktuRespon;
  final String kecamatan;
  final String kelurahan;
  final String topik;
  final String kategori;
  final int instansiId;
  final String instansi;
  final String latitude;
  final String longitude;
  final int userId;
  final String nik;
  final String namaWarga;
  final String namaAuthor;
  final String namaNik;
  final String alamatNik;
  final String alamat;
  final String jenisKelamin;
  final String telepon;
  final String email;
  final String foto;
  final bool jawaban;
  final String? tindakLanjut;
  final List<TanggapanDetailModel> tanggapanIds;
  final String status;
  final String socialMedia;
  final String warna;

  KeluhanDetailModel({
    required this.id,
    required this.name,
    required this.keluhan,
    required this.channel,
    required this.tanggalKeluhan,
    required this.tanggalSelesai,
    required this.waktuRespon,
    required this.kecamatan,
    required this.kelurahan,
    required this.topik,
    required this.kategori,
    required this.instansiId,
    required this.instansi,
    required this.latitude,
    required this.longitude,
    required this.userId,
    required this.nik,
    required this.namaWarga,
    required this.namaAuthor,
    required this.namaNik,
    required this.alamatNik,
    required this.alamat,
    required this.jenisKelamin,
    required this.telepon,
    required this.email,
    required this.foto,
    required this.jawaban,
    required this.tindakLanjut,
    required this.tanggapanIds,
    required this.status,
    required this.socialMedia,
    required this.warna,
  });

  factory KeluhanDetailModel.fromJson(Map<String, dynamic> json) {
    return KeluhanDetailModel(
      id: json['id'] ?? 0,
      name: json['name'] is bool ? '' : (json['name']?.toString() ?? ''),
      keluhan:
          json['keluhan'] is bool ? '' : (json['keluhan']?.toString() ?? ''),
      channel:
          json['channel'] is bool ? '' : (json['channel']?.toString() ?? ''),
      tanggalKeluhan: json['tanggal_keluhan'] is bool
          ? ''
          : (json['tanggal_keluhan']?.toString() ?? ''),
      tanggalSelesai: json['tanggal_selesai'] is bool
          ? ''
          : (json['tanggal_selesai']?.toString() ?? ''),
      waktuRespon: json['waktu_respon'] ?? 0,
      kecamatan: json['kecamatan'] is bool
          ? ''
          : (json['kecamatan']?.toString() ?? ''),
      kelurahan: json['kelurahan'] is bool
          ? ''
          : (json['kelurahan']?.toString() ?? ''),
      topik: json['topik'] is bool ? '' : (json['topik']?.toString() ?? ''),
      kategori:
          json['kategori'] is bool ? '' : (json['kategori']?.toString() ?? ''),
      instansiId: json['instansi_id'] ?? 0,
      instansi:
          json['instansi'] is bool ? '' : (json['instansi']?.toString() ?? ''),
      latitude:
          json['latitude'] is bool ? '' : (json['latitude']?.toString() ?? ''),
      longitude: json['longitude'] is bool
          ? ''
          : (json['longitude']?.toString() ?? ''),
      userId: json['user_id'] ?? 0,
      nik: json['nik'] is bool ? '' : (json['nik']?.toString() ?? ''),
      namaWarga: json['nama_warga'] is bool
          ? ''
          : (json['nama_warga']?.toString() ?? ''),
      namaAuthor: json['nama_author'] is bool
          ? ''
          : (json['nama_author']?.toString() ?? ''),
      namaNik: json['nama_nik'] is bool ? '' : (json['nama_nik'] ?? ''),
      alamatNik: json['alamat_nik'] is bool ? '' : (json['alamat_nik'] ?? ''),
      alamat: json['alamat'] is bool ? '' : (json['alamat'] ?? ''),
      jenisKelamin: json['jenis_kelamin'] is bool
          ? ''
          : (json['jenis_kelamin']?.toString() ?? ''),
      telepon:
          json['telepon'] is bool ? '' : (json['telepon']?.toString() ?? ''),
      email: json['email'] is bool ? '' : (json['email']?.toString() ?? ''),
      foto: json['foto'] is bool ? '' : (json['foto']?.toString() ?? ''),
      jawaban: _parseBool(json['jawaban']),
      tindakLanjut: json['tindak_lanjut'],
      tanggapanIds: json['tanggapan_ids'] != null
          ? (json['tanggapan_ids'] as List)
              .map((item) => TanggapanDetailModel.fromJson(item))
              .toList()
          : [],
      status: json['status'] is bool ? '' : (json['status']?.toString() ?? ''),
      socialMedia: json['social_media'] is bool
          ? ''
          : (json['social_media']?.toString() ?? ''),
      warna: json['warna'] is bool
          ? '#66BB6A'
          : (json['warna']?.toString() ?? '#66BB6A'),
    );
  }

  // Helper untuk mengkonversi warna hex ke Color
  Color get statusColor {
    try {
      return Color(int.parse(warna.replaceFirst('#', '0xFF')));
    } catch (e) {
      return const Color(0xFF66BB6A); // Default green color
    }
  }

  // Helper untuk koordinat
  String get koordinat {
    if (latitude.isNotEmpty && longitude.isNotEmpty) {
      return '$latitude, $longitude';
    }
    return '';
  }

  // Helper untuk status yang lebih readable
  String get statusText {
    switch (status.toUpperCase()) {
      case 'SELESAI':
        return 'Selesai';
      case 'PROSES':
        return 'Dalam Proses';
      case 'PENDING':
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

  // Helper untuk waktu respon yang readable
  String get waktuResponText {
    if (waktuRespon == 0) {
      return 'Belum ada respon';
    } else if (waktuRespon == 1) {
      return '1 hari';
    } else {
      return '$waktuRespon hari';
    }
  }

  // Helper untuk mengecek apakah pengaduan dari OPD
  bool get isFromOPDSubmitter {
    // Cek berdasarkan channel atau indicator lain yang menunjukkan OPD
    // Cek berdasarkan email domain pemerintah
    if (email.contains('@surabaya.go.id') ||
        email.contains('mediacenter@') ||
        email.contains('@pemkotsby.go.id')) {
      return true;
    }

    // Cek berdasarkan nama author yang mengandung kata kunci OPD
    final namaLower = namaAuthor.toLowerCase();
    if (namaLower.contains('dinas') ||
        namaLower.contains('admin') ||
        namaLower.contains('petugas') ||
        namaLower.contains('opd')) {
      return true;
    }

    return false;
  }

  // Helper untuk mendapatkan nama yang tepat berdasarkan sumber pengaduan
  String get displayName {
    if (isFromOPDSubmitter) {
      // Untuk OPD, gunakan namaWarga (field khusus OPD)
      return namaWarga.isNotEmpty ? namaWarga : namaAuthor;
    } else {
      // Untuk user biasa, gunakan namaNik
      return namaNik.isNotEmpty ? namaNik : namaAuthor;
    }
  }

  // Helper method untuk parsing boolean yang fleksibel
  static bool _parseBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }
}

class TanggapanDetailModel {
  final int id;
  final String tanggapan;
  final String tanggalTanggapan;
  final String tanggalTindakLanjut;
  final bool foto;
  final String? namaPengirim; // Nama pengirim jika ada
  final String? role; // Role pengirim (opd/user) jika ada
  final bool? fromOPD; // Flag dari OPD jika ada

  TanggapanDetailModel({
    required this.id,
    required this.tanggapan,
    required this.tanggalTanggapan,
    required this.tanggalTindakLanjut,
    required this.foto,
    this.namaPengirim,
    this.role,
    this.fromOPD,
  });

  factory TanggapanDetailModel.fromJson(Map<String, dynamic> json) {
    return TanggapanDetailModel(
      id: json['id'] ?? 0,
      tanggapan: json['tanggapan'] is bool
          ? ''
          : (json['tanggapan']?.toString() ?? ''),
      tanggalTanggapan: json['tanggal_tanggapan'] is bool
          ? ''
          : (json['tanggal_tanggapan']?.toString() ?? ''),
      tanggalTindakLanjut: json['tanggal_tindak_lanjut'] is bool
          ? ''
          : (json['tanggal_tindak_lanjut']?.toString() ?? ''),
      foto: KeluhanDetailModel._parseBool(json['foto']),
      namaPengirim: (json['nama_pengirim'] is bool
              ? null
              : json['nama_pengirim']?.toString()) ??
          (json['user'] is bool ? null : json['user']?.toString()) ??
          (json['sender'] is bool ? null : json['sender']?.toString()),
      role: (json['role'] is bool ? null : json['role']?.toString()) ??
          (json['sender_type'] is bool
              ? null
              : json['sender_type']?.toString()),
      fromOPD: json['from_opd'] ?? json['is_opd'],
    );
  }

  // Helper untuk menentukan apakah dari OPD berdasarkan indeks
  bool isFromOPD(int index) {
    // Jika ada field fromOPD, gunakan itu
    if (fromOPD != null) return fromOPD!;

    // Jika ada role, cek apakah mengandung kata kunci OPD
    if (role != null) {
      final roleStr = role!.toLowerCase();
      return roleStr.contains('opd') ||
          roleStr.contains('dinas') ||
          roleStr.contains('admin') ||
          roleStr.contains('petugas');
    }

    // Fallback: berdasarkan pola - tanggapan ganjil (0, 2, 4...) dari OPD
    // tanggapan genap (1, 3, 5...) dari user
    return index % 2 == 0;
  }

  // Helper untuk format tanggal
  String get formattedDate {
    try {
      if (tanggalTanggapan.isEmpty) return '';

      final parts = tanggalTanggapan.split(' ');
      if (parts.length >= 2) {
        final datePart = parts[0];
        final timePart = parts[1];
        return '$datePart • $timePart';
      }
      return tanggalTanggapan;
    } catch (e) {
      return tanggalTanggapan;
    }
  }

  // Helper untuk format tindak lanjut
  String get formattedTindakLanjut {
    try {
      if (tanggalTindakLanjut.isEmpty) return '';

      final parts = tanggalTindakLanjut.split(' ');
      if (parts.length >= 2) {
        final datePart = parts[0];
        final timePart = parts[1];
        return '$datePart • $timePart';
      }
      return tanggalTindakLanjut;
    } catch (e) {
      return tanggalTindakLanjut;
    }
  }
}

class KeluhanDetailResponse {
  final bool status;
  final KeluhanDetailModel result;
  final String? message;

  KeluhanDetailResponse({
    required this.status,
    required this.result,
    this.message,
  });

  factory KeluhanDetailResponse.fromJson(Map<String, dynamic> json) {
    return KeluhanDetailResponse(
      status: json['status'] ?? false,
      result: KeluhanDetailModel.fromJson(json['result'] ?? {}),
      message: json['message'],
    );
  }
}
