class KeluhanSubmissionModel {
  final String keluhan;
  final int kategoriId;
  final int topikId;
  final int instansiId;
  final String alamat;
  final String latitude;
  final String longitude;
  final int kecamatanId;
  final int kelurahanId;
  final int? kecamatanMedcenId; // ID untuk API Mediacenter
  final int? kelurahanMedcenId; // ID untuk API Mediacenter
  final String? fotoPath;

  KeluhanSubmissionModel({
    required this.keluhan,
    required this.kategoriId,
    required this.topikId,
    required this.instansiId,
    required this.alamat,
    required this.latitude,
    required this.longitude,
    required this.kecamatanId,
    required this.kelurahanId,
    this.kecamatanMedcenId,
    this.kelurahanMedcenId,
    this.fotoPath,
  });

  Map<String, dynamic> toJson() {
    return {
      'keluhan': keluhan,
      'kategori_id': kategoriId,
      'topik_id': topikId,
      'instansi_id': instansiId,
      'alamat': alamat,
      'latitude': latitude,
      'longitude': longitude,
      'kecamatan_id': kecamatanId,
      'kelurahan_id': kelurahanId,
    };
  }
}

class KeluhanSubmissionResponse {
  final bool status;
  final String message;
  final Map<String, dynamic>? data;
  final String? noTicket;
  final String? tanggalKeluhan;

  KeluhanSubmissionResponse({
    required this.status,
    required this.message,
    this.data,
    this.noTicket,
    this.tanggalKeluhan,
  });

  factory KeluhanSubmissionResponse.fromJson(Map<String, dynamic> json) {
    // Handle nested result structure
    final result = json['result'];
    String? noTicket;
    String? tanggalKeluhan;
    String message = '';
    bool isSuccess = false;

    if (result != null) {
      // Check if there's success data even if status is 500
      if (result['data'] != null && result['data']['no_ticket'] != null) {
        noTicket = result['data']['no_ticket'];
        tanggalKeluhan = result['data']['tanggal_keluhan'];
        message = 'Keluhan berhasil dibuat dengan nomor tiket: $noTicket';
        isSuccess = true;
      } else if (result['status'] == 'success') {
        isSuccess = true;
        message = 'Keluhan berhasil disubmit';
      } else {
        message = result['message'] ?? 'Gagal mengirim keluhan';
        isSuccess = false;
      }
    } else {
      message = json['message'] ?? 'Unknown error';
      isSuccess = json['status'] ?? false;
    }

    return KeluhanSubmissionResponse(
      status: isSuccess,
      message: message,
      data: json['data'],
      noTicket: noTicket,
      tanggalKeluhan: tanggalKeluhan,
    );
  }
}
