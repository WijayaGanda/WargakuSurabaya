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
  final int? roleId; // Tambahkan properti role ID
  final String?
      isKecKel; // Field untuk mengecek apakah user kecamatan/kelurahan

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
    this.roleId, // Tambahan role ID
    this.isKecKel,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    String userRole = 'user'; // Default role
    int? userRoleId; // Default role ID

    // Ambil role dari array roles jika ada
    if (json['role'] is List && (json['role'] as List).isNotEmpty) {
      final roleData = (json['role'] as List).first;
      if (roleData is Map<String, dynamic>) {
        if (roleData['name'] != null) {
          userRole = roleData['name'].toString().toLowerCase();
        }
        if (roleData['id'] != null) {
          userRoleId = int.tryParse(roleData['id'].toString());
        }
      }
    } else if (json['role'] is String) {
      userRole = json['role'].toString().toLowerCase();
    }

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
      role: userRole, // Use processed role
      roleId: userRoleId, // Use processed role ID
      isKecKel: json['is_kec_kel']?.toString(),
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
      'roleId': roleId, // Tambahkan role ID ke JSON
      'is_kec_kel': isKecKel,
    };
  }

  // Helper methods untuk mengecek role
  bool isAdmin() {
    return role == 'opd' || role == 'admin';
  }

  bool isUser() {
    return role == 'user';
  }

  // Method untuk mengecek apakah user bisa menggunakan fitur chat
  bool canUseChat() {
    // Jika is_kec_kel tidak null dan tidak kosong, maka user tidak bisa chat
    return isKecKel == null || isKecKel?.isEmpty == true;
  }

  // Method untuk mendapatkan role display name
  String getRoleDisplayName() {
    switch (role) {
      case 'opd':
        return 'OPD';
      case 'admin':
        return 'Admin';
      case 'user':
        return 'User';
      default:
        return 'User';
    }
  }
}
