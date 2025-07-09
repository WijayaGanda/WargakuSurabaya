class UserResponseModel {
  final bool status;
  final String message;
  final int statusCode;
  final String? tokenMedcen;
  final String? statusUpdateLastLogin;
  final UserData? data;

  UserResponseModel({
    required this.status,
    required this.message,
    required this.statusCode,
    this.tokenMedcen,
    this.statusUpdateLastLogin,
    this.data,
  });

  factory UserResponseModel.fromJson(Map<String, dynamic> json) {
    return UserResponseModel(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      tokenMedcen: json['tokenMedcen'],
      statusUpdateLastLogin: json['statusUpdateLastLogin'],
      data: json['data'] != null ? UserData.fromJson(json['data']) : null,
    );
  }
}

class UserData {
  final int id;
  final String name;
  final String email;
  final String nik;
  final String phone;
  final String dateOfBirth;
  final String sex;
  final String? deletedAt;
  final String status;
  final String? username;
  final String? ket;
  final int? instansiIdMedcen;
  final String? isKecKel;
  final String? kirimVerifikasiEmail;
  final String lastLogin;
  final AddressData? address;
  final List<RoleData> roles;
  final List<EventLogout> eventLogout;

  UserData({
    required this.id,
    required this.name,
    required this.email,
    required this.nik,
    required this.phone,
    required this.dateOfBirth,
    required this.sex,
    this.deletedAt,
    required this.status,
    this.username,
    this.ket,
    this.instansiIdMedcen,
    this.isKecKel,
    this.kirimVerifikasiEmail,
    required this.lastLogin,
    this.address,
    required this.roles,
    required this.eventLogout,
  });

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      nik: json['nik'] ?? '',
      phone: json['phone'] ?? '',
      dateOfBirth: json['date_of_birth'] ?? '',
      sex: json['sex'] ?? '',
      deletedAt: json['deleted_at'],
      status: json['status'] ?? '',
      username: json['username'],
      ket: json['ket'],
      instansiIdMedcen: json['instansi_id_medcen'],
      isKecKel: json['is_kec_kel'],
      kirimVerifikasiEmail: json['kirim_verifikasi_email'],
      lastLogin: json['last_login'] ?? '',
      address: json['address'] != null
          ? AddressData.fromJson(json['address'])
          : null,
      roles: json['role'] != null
          ? List<RoleData>.from(json['role'].map((x) => RoleData.fromJson(x)))
          : [],
      eventLogout: json['event_logout'] != null
          ? List<EventLogout>.from(
              json['event_logout'].map((x) => EventLogout.fromJson(x)))
          : [],
    );
  }

  // Method untuk mendapatkan role utama
  String getPrimaryRole() {
    if (roles.isEmpty) return 'user';
    return roles.first.name.toLowerCase();
  }

  // Method untuk mengecek apakah user adalah admin/OPD
  bool isAdmin() {
    return getPrimaryRole() == 'opd' || getPrimaryRole() == 'admin';
  }

  // Method untuk mengecek apakah user adalah user biasa
  bool isUser() {
    return getPrimaryRole() == 'user';
  }
}

class AddressData {
  final String address;
  final String provinsi;
  final String kotaKabupaten;
  final String kecamatan;
  final String kelurahan;
  final bool isSurabaya;

  AddressData({
    required this.address,
    required this.provinsi,
    required this.kotaKabupaten,
    required this.kecamatan,
    required this.kelurahan,
    required this.isSurabaya,
  });

  factory AddressData.fromJson(Map<String, dynamic> json) {
    return AddressData(
      address: json['address'] ?? '',
      provinsi: json['provinsi'] ?? '',
      kotaKabupaten: json['kota_kabupaten'] ?? '',
      kecamatan: json['kecamatan'] ?? '',
      kelurahan: json['kelurahan'] ?? '',
      isSurabaya: json['is_surabaya'] ?? false,
    );
  }
}

class RoleData {
  final int id;
  final String name;
  final String guardName;
  final String createdAt;
  final String updatedAt;
  final String? deletedAt;
  final PivotData pivot;

  RoleData({
    required this.id,
    required this.name,
    required this.guardName,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.pivot,
  });

  factory RoleData.fromJson(Map<String, dynamic> json) {
    return RoleData(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      guardName: json['guard_name'] ?? '',
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      deletedAt: json['deleted_at'],
      pivot: PivotData.fromJson(json['pivot'] ?? {}),
    );
  }
}

class PivotData {
  final int modelId;
  final int roleId;

  PivotData({
    required this.modelId,
    required this.roleId,
  });

  factory PivotData.fromJson(Map<String, dynamic> json) {
    return PivotData(
      modelId: json['model_id'] ?? 0,
      roleId: json['role_id'] ?? 0,
    );
  }
}

class EventLogout {
  final int idMEventLogout;
  final String namaEventLogout;
  final int jumlahWaktuDurasi;

  EventLogout({
    required this.idMEventLogout,
    required this.namaEventLogout,
    required this.jumlahWaktuDurasi,
  });

  factory EventLogout.fromJson(Map<String, dynamic> json) {
    return EventLogout(
      idMEventLogout: json['id_m_event_logout'] ?? 0,
      namaEventLogout: json['nama_event_logout'] ?? '',
      jumlahWaktuDurasi: json['jumlah_waktu_durasi'] ?? 0,
    );
  }
}
