class TanggapanModel {
  final String tanggapan;
  final String tanggalTanggapan;
  final String tanggalTindakLanjut;
  final String? fotoUrl; // Ubah dari bool ke String? untuk menyimpan URL foto
  final String? user;
  final String? instansi;
  final String? namaPengirim; // Field baru untuk nama pengirim yang sebenarnya

  TanggapanModel({
    required this.tanggapan,
    required this.tanggalTanggapan,
    required this.tanggalTindakLanjut,
    this.fotoUrl,
    this.user,
    this.instansi,
    this.namaPengirim,
  });

  // Helper getter untuk cek apakah ada foto
  bool get hasFoto => fotoUrl != null && fotoUrl!.isNotEmpty;

  factory TanggapanModel.fromJson(Map<String, dynamic> json) {
    return TanggapanModel(
      tanggapan: json['tanggapan'] ?? '',
      tanggalTanggapan: json['tanggal_tanggapan'] ?? '',
      tanggalTindakLanjut: json['tanggal_tindak_lanjut'] ?? '',
      fotoUrl: _parseFoto(json['foto']),
      user: json['user'], // Biarkan null jika memang null
      instansi: json['instansi'],
      namaPengirim: json['nama_pengirim'] ??
          json['user'], // Field baru untuk nama pengirim asli
    );
  }

  // Helper method untuk parsing foto yang fleksibel
  static String? _parseFoto(dynamic value) {
    if (value is String && value.isNotEmpty) {
      return value; // Return URL string
    }
    if (value is bool && value == true) {
      return null; // Jika true tapi tidak ada URL, return null
    }
    return null; // false atau null
  }

  Map<String, dynamic> toJson() {
    return {
      'tanggapan': tanggapan,
      'tanggal_tanggapan': tanggalTanggapan,
      'tanggal_tindak_lanjut': tanggalTindakLanjut,
      'foto': fotoUrl,
      'user': user,
      'instansi': instansi,
      'nama_pengirim': namaPengirim,
    };
  }

  // Helper untuk format tanggal
  String get formattedDate {
    try {
      // Assuming format is "dd-MM-yyyy HH:mm"
      final parts = tanggalTanggapan.split(' ');
      if (parts.length >= 2) {
        final datePart = parts[0];
        final timePart = parts[1];
        return '$datePart\n$timePart';
      }
      return tanggalTanggapan;
    } catch (e) {
      return tanggalTanggapan;
    }
  }
}

class TanggapanResponse {
  final bool status;
  final List<TanggapanModel> result;
  final String? message;

  TanggapanResponse({
    required this.status,
    required this.result,
    this.message,
  });

  factory TanggapanResponse.fromJson(Map<String, dynamic> json) {
    return TanggapanResponse(
      status: json['status'] ?? false,
      result: json['result'] != null
          ? (json['result'] as List)
              .map((item) => TanggapanModel.fromJson(item))
              .toList()
          : [],
      message: json['message'],
    );
  }
}
