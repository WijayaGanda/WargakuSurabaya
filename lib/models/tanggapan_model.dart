class TanggapanModel {
  final String tanggapan;
  final String tanggalTanggapan;
  final String tanggalTindakLanjut;
  final bool foto;
  final String? user;
  final String? instansi;

  TanggapanModel({
    required this.tanggapan,
    required this.tanggalTanggapan,
    required this.tanggalTindakLanjut,
    required this.foto,
    this.user,
    this.instansi,
  });

  factory TanggapanModel.fromJson(Map<String, dynamic> json) {
    return TanggapanModel(
      tanggapan: json['tanggapan'] ?? '',
      tanggalTanggapan: json['tanggal_tanggapan'] ?? '',
      tanggalTindakLanjut: json['tanggal_tindak_lanjut'] ?? '',
      foto: json['foto'] ?? false,
      user: json['user'], // Biarkan null jika memang null
      instansi: json['instansi'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tanggapan': tanggapan,
      'tanggal_tanggapan': tanggalTanggapan,
      'tanggal_tindak_lanjut': tanggalTindakLanjut,
      'foto': foto,
      'user': user,
      'instansi': instansi,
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
