class PengaduanAdminModel {
  final String id;
  final String judul;
  final String deskripsi;
  final String status;
  final String kategori;
  final String namaWarga;
  final String nomorTelepon;
  final String alamat;
  final DateTime tanggalPengaduan;
  final String? fotoPath;
  final String? catatan;
  final DateTime? tanggalTanggapi;

  PengaduanAdminModel({
    required this.id,
    required this.judul,
    required this.deskripsi,
    required this.status,
    required this.kategori,
    required this.namaWarga,
    required this.nomorTelepon,
    required this.alamat,
    required this.tanggalPengaduan,
    this.fotoPath,
    this.catatan,
    this.tanggalTanggapi,
  });

  factory PengaduanAdminModel.fromJson(Map<String, dynamic> json) {
    return PengaduanAdminModel(
      id: json['id'] ?? '',
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      status: json['status'] ?? 'Pending',
      kategori: json['kategori'] ?? '',
      namaWarga: json['nama_warga'] ?? '',
      nomorTelepon: json['nomor_telepon'] ?? '',
      alamat: json['alamat'] ?? '',
      tanggalPengaduan: DateTime.parse(json['tanggal_pengaduan'] ?? DateTime.now().toString()),
      fotoPath: json['foto_path'],
      catatan: json['catatan'],
      tanggalTanggapi: json['tanggal_tanggapi'] != null 
          ? DateTime.parse(json['tanggal_tanggapi']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'judul': judul,
      'deskripsi': deskripsi,
      'status': status,
      'kategori': kategori,
      'nama_warga': namaWarga,
      'nomor_telepon': nomorTelepon,
      'alamat': alamat,
      'tanggal_pengaduan': tanggalPengaduan.toIso8601String(),
      'foto_path': fotoPath,
      'catatan': catatan,
      'tanggal_tanggapi': tanggalTanggapi?.toIso8601String(),
    };
  }
}
