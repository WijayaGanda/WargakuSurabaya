class UserModel {
  final String username;
  final String nik;
  final String nama;
  final String email;
  final String? nomorTelepon;
  final String? jenisKelamin;
  final String? kecamatan;
  final String? kelurahan;
  final String? alamat;

  UserModel({
    required this.username,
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
      username: (json['username'] ?? '').toString(),
      nik: (json['nik'] ?? '').toString(),
      nama: (json['nama'] ?? json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      nomorTelepon: (json['nomor_telepon'] ?? json['phone']).toString(),
      jenisKelamin: (json['jenis_kelamin'] ?? json['gender']).toString(),
      kecamatan: (json['kecamatan']).toString(),
      kelurahan: (json['kelurahan']).toString(),
      alamat: (json['alamat'] ?? json['address']).toString(),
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
