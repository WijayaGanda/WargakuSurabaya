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
  final String? dateOfBirth;
  final Map<String, dynamic>? address;
  final String? status;
  final String role; // Tambahkan properti role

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
    this.dateOfBirth,
    this.address,
    this.status,
    this.role = 'user', // Default role adalah 'user'
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      username: (json['username'] ?? '').toString(),
      nik: (json['nik'] ?? '').toString(),
      nama: (json['nama'] ?? json['name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      nomorTelepon:
          (json['nomorTelepon'] ?? json['nomor_telepon'] ?? json['phone'] ?? '')
              .toString(),
      jenisKelamin:
          (json['jenis_kelamin'] ?? json['gender'] ?? json['sex'] ?? '')
              .toString(),
      kecamatan: (json['kecamatan'] ?? '').toString(),
      kelurahan: (json['kelurahan'] ?? '').toString(),
      alamat: (json['alamat'] ?? json['address'] ?? '').toString(),
      dateOfBirth: (json['date_of_birth'] ??
              json['dateOfBirth'] ??
              json['tanggal_lahir'] ??
              '')
          .toString(),
      address: json['address'] is Map<String, dynamic> ? json['address'] : null,
      status: (json['status'] ?? '').toString(),
      role: (json['role'] ?? 'user').toString(), // Ambil role dari JSON
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'nik': nik,
      'nama': nama,
      'email': email,
      'nomorTelepon': nomorTelepon,
      'jenis_kelamin': jenisKelamin,
      'kecamatan': kecamatan,
      'kelurahan': kelurahan,
      'alamat': alamat,
      'date_of_birth': dateOfBirth,
      'address': address,
      'status': status,
      'role': role, // Tambahkan role ke JSON
    };
  }
}
