class KategoriKeluhanModel {
  final int id;
  final String namaKategori;

  KategoriKeluhanModel({
    required this.id,
    required this.namaKategori,
  });

  factory KategoriKeluhanModel.fromJson(Map<String, dynamic> json) {
    return KategoriKeluhanModel(
      id: json['id'] ?? 0,
      namaKategori: json['nama_kategori'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_kategori': namaKategori,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is KategoriKeluhanModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class TopikKeluhanModel {
  final int id;
  final String namaTopik;
  final String jenisTopik;
  final List<InstansiModel> instansiList;

  TopikKeluhanModel({
    required this.id,
    required this.namaTopik,
    required this.jenisTopik,
    required this.instansiList,
  });

  factory TopikKeluhanModel.fromJson(Map<String, dynamic> json) {
    List<InstansiModel> instansiList = [];
    if (json['instansi'] != null && json['instansi'] is List) {
      instansiList = (json['instansi'] as List)
          .map((item) => InstansiModel.fromJson({
                'id': item['id'],
                'nama_instansi': item['name'],
              }))
          .toList();
    }

    return TopikKeluhanModel(
      id: json['id'] ?? 0,
      namaTopik: json['name'] ?? '',
      jenisTopik: json['jenis_topik'] ?? '',
      instansiList: instansiList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': namaTopik,
      'jenis_topik': jenisTopik,
      'instansi': instansiList.map((e) => e.toJson()).toList(),
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TopikKeluhanModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class WilayahModel {
  final int id;
  final String nama;
  final int? medcenId; // ID untuk Mediacenter API

  WilayahModel({
    required this.id,
    required this.nama,
    this.medcenId,
  });
  factory WilayahModel.fromJson(Map<String, dynamic> json) {
    int id;
    String nama;
    int? medcenId;

    // Untuk kecamatan, gunakan m_kecamatan_id dan nm_kecamatan
    if (json['m_kecamatan_id'] != null && json['nm_kecamatan'] != null) {
      // Ini data kecamatan
      id = json['m_kecamatan_id'];
      nama = json['nm_kecamatan'] ?? '';
      medcenId = json['kecamatan_medcen_id']; // ID untuk Mediacenter API
    } else if (json['nm_kelurahan'] != null) {
      // Ini data kelurahan
      id = json['id'] ?? 0;
      nama = json['nm_kelurahan'] ?? '';
      medcenId = json['kelurahan_medcen_id']; // ID untuk Mediacenter API
    } else {
      // Fallback
      id = json['id'] ?? 0;
      nama = json['nama'] ?? '';
      medcenId = json['medcen_id'];
    }

    return WilayahModel(
      id: id,
      nama: nama,
      medcenId: medcenId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'medcen_id': medcenId,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is WilayahModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class InstansiModel {
  final int id;
  final String namaInstansi;

  InstansiModel({
    required this.id,
    required this.namaInstansi,
  });

  factory InstansiModel.fromJson(Map<String, dynamic> json) {
    return InstansiModel(
      id: json['id'] ?? 0,
      namaInstansi: json['nama_instansi'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_instansi': namaInstansi,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is InstansiModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
