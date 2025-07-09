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
      name: json['name'] ?? '',
      keluhan: json['keluhan'] ?? '',
      channel: json['channel'] ?? '',
      tanggalKeluhan: json['tanggal_keluhan'] ?? '',
      tanggalSelesai: json['tanggal_selesai'] ?? '',
      waktuRespon: json['waktu_respon'] ?? 0,
      kecamatan: json['kecamatan'] ?? '',
      kelurahan: json['kelurahan'] ?? '',
      topik: json['topik'] ?? '',
      kategori: json['kategori'] ?? '',
      instansiId: json['instansi_id'] ?? 0,
      instansi: json['instansi'] ?? '',
      latitude: json['latitude'] ?? '',
      longitude: json['longitude'] ?? '',
      userId: json['user_id'] ?? 0,
      nik: json['nik'] ?? '',
      namaWarga: json['nama_warga'] ?? '',
      namaAuthor: json['nama_author'] ?? '',
      namaNik: json['nama_nik'] ?? '',
      alamatNik: json['alamat_nik'] ?? '',
      alamat: json['alamat'] ?? '',
      jenisKelamin: json['jenis_kelamin'] ?? '',
      telepon: json['telepon'] ?? '',
      email: json['email'] ?? '',
      foto: json['foto'] ?? '',
      jawaban: _parseBool(json['jawaban']),
      tindakLanjut: json['tindak_lanjut'],
      tanggapanIds: json['tanggapan_ids'] != null
          ? (json['tanggapan_ids'] as List)
              .map((item) => TanggapanDetailModel.fromJson(item))
              .toList()
          : [],
      status: json['status'] ?? '',
      socialMedia: json['social_media'] ?? '',
      warna: json['warna'] ?? '#66BB6A',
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
      tanggapan: json['tanggapan'] ?? '',
      tanggalTanggapan: json['tanggal_tanggapan'] ?? '',
      tanggalTindakLanjut: json['tanggal_tindak_lanjut'] ?? '',
      foto: KeluhanDetailModel._parseBool(json['foto']),
      namaPengirim: json['nama_pengirim'] ?? json['user'] ?? json['sender'],
      role: json['role'] ?? json['sender_type'],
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
