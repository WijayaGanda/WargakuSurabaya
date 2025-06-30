class UserModel {
  final String nik;
  final String nama;
  final String email;
  final String? nomorTelepon;
  final String? jenisKelamin;
  final String? kecamatan;
  final String? kelurahan;
  final String? alamat;

  UserModel({
    required this.nik,
    required this.nama,
    required this.email,
    this.nomorTelepon,
    this.jenisKelamin,
    this.kecamatan,
    this.kelurahan,
    this.alamat,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      nik: json['nik'] ?? '',
      nama: json['nama'] ?? json['name'] ?? '',
      email: json['email'] ?? '',
      nomorTelepon: json['nomor_telepon'] ?? json['phone'],
      jenisKelamin: json['jenis_kelamin'] ?? json['gender'],
      kecamatan: json['kecamatan'],
      kelurahan: json['kelurahan'],
      alamat: json['alamat'] ?? json['address'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nik': nik,
      'nama': nama,
      'email': email,
      'nomor_telepon': nomorTelepon,
      'jenis_kelamin': jenisKelamin,
      'kecamatan': kecamatan,
      'kelurahan': kelurahan,
      'alamat': alamat,
    };
  }
}