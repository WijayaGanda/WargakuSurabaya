class WilayahStrategisModel {
  final int id;
  final String nama;
  final String alamat;
  final double longitude;
  final double latitude;

  WilayahStrategisModel({
    required this.id,
    required this.nama,
    required this.alamat,
    required this.longitude,
    required this.latitude,
  });

  factory WilayahStrategisModel.fromJson(Map<String, dynamic> json) {
    return WilayahStrategisModel(
      id: json['id_m_wilayah_strategis'] ?? 0,
      nama: json['nama_wilayah_strategis'] ?? '',
      alamat: json['alamat_wilayah_strategis'] ?? '',
      longitude: double.tryParse(
              json['longitude_wilayah_strategis']?.toString() ?? '0') ??
          0.0,
      latitude: double.tryParse(
              json['latitude_wilayah_strategis']?.toString() ?? '0') ??
          0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_m_wilayah_strategis': id,
      'nama_wilayah_strategis': nama,
      'alamat_wilayah_strategis': alamat,
      'longitude_wilayah_strategis': longitude.toString(),
      'latitude_wilayah_strategis': latitude.toString(),
    };
  }
}

class WilayahStrategisResponse {
  final bool status;
  final String message;
  final int statusCode;
  final List<WilayahStrategisModel> data;

  WilayahStrategisResponse({
    required this.status,
    required this.message,
    required this.statusCode,
    required this.data,
  });

  factory WilayahStrategisResponse.fromJson(Map<String, dynamic> json) {
    return WilayahStrategisResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      data: json['data'] != null
          ? (json['data'] as List)
              .map((item) => WilayahStrategisModel.fromJson(item))
              .toList()
          : [],
    );
  }
}
