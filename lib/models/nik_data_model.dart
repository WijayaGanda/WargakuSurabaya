class NikData {
  final String noKk;
  final String provinsi;
  final String idProvinsi;
  final String kabupaten;
  final String idKabupaten;
  final String kecamatan;
  final String idKecamatan;
  final String idKecamatanMc;
  final String kelurahan;
  final String idKelurahan;
  final String idKelurahanMc;
  final String kodeWilayah;
  final String alamat;
  final String rt;
  final String rw;
  final String statusKeberadaan;
  final String nik;
  final String namaLengkap;
  final String statusKawin;
  final String jenisKelamin;
  final String tempatLahir;
  final String tglLahir;
  final String agama;
  final String pekerjaan;
  final String pendidikan;
  final String golDarah;
  final String noAktaLahir;
  final String hubKeluarga;
  final String namaAyah;
  final String namaIbu;
  final String? isMbr;

  NikData({
    required this.noKk,
    required this.provinsi,
    required this.idProvinsi,
    required this.kabupaten,
    required this.idKabupaten,
    required this.kecamatan,
    required this.idKecamatan,
    required this.idKecamatanMc,
    required this.kelurahan,
    required this.idKelurahan,
    required this.idKelurahanMc,
    required this.kodeWilayah,
    required this.alamat,
    required this.rt,
    required this.rw,
    required this.statusKeberadaan,
    required this.nik,
    required this.namaLengkap,
    required this.statusKawin,
    required this.jenisKelamin,
    required this.tempatLahir,
    required this.tglLahir,
    required this.agama,
    required this.pekerjaan,
    required this.pendidikan,
    required this.golDarah,
    required this.noAktaLahir,
    required this.hubKeluarga,
    required this.namaAyah,
    required this.namaIbu,
    this.isMbr,
  });

  factory NikData.fromJson(Map<String, dynamic> json) {
    return NikData(
      noKk: json['no_kk'] ?? '',
      provinsi: json['provinsi'] ?? '',
      idProvinsi: json['id_provinsi'] ?? '',
      kabupaten: json['kabupaten'] ?? '',
      idKabupaten: json['id_kabupaten'] ?? '',
      kecamatan: json['kecamatan'] ?? '',
      idKecamatan: json['id_kecamatan']?.toString() ?? '',
      idKecamatanMc: json['id_kecamatan_mc']?.toString() ?? '',
      kelurahan: json['kelurahan'] ?? '',
      idKelurahan: json['id_kelurahan']?.toString() ?? '',
      idKelurahanMc: json['id_kelurahan_mc']?.toString() ?? '',
      kodeWilayah: json['kode_wilayah'] ?? '',
      alamat: json['alamat'] ?? '',
      rt: json['rt'] ?? '',
      rw: json['rw'] ?? '',
      statusKeberadaan: json['status_keberadaan'] ?? '',
      nik: json['nik'] ?? '',
      namaLengkap: json['nama_lengkap'] ?? '',
      statusKawin: json['status_kawin'] ?? '',
      jenisKelamin: json['jenis_kelamin'] ?? '',
      tempatLahir: json['tempat_lahir'] ?? '',
      tglLahir: json['tgl_lahir'] ?? '',
      agama: json['agama'] ?? '',
      pekerjaan: json['pekerjaan'] ?? '',
      pendidikan: json['pendidikan'] ?? '',
      golDarah: json['gol_darah'] ?? '',
      noAktaLahir: json['no_akta_lahir'] ?? '',
      hubKeluarga: json['hub_keluarga'] ?? '',
      namaAyah: json['nama_ayah'] ?? '',
      namaIbu: json['nama_ibu'] ?? '',
      isMbr: json['is_mbr'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'no_kk': noKk,
      'provinsi': provinsi,
      'id_provinsi': idProvinsi,
      'kabupaten': kabupaten,
      'id_kabupaten': idKabupaten,
      'kecamatan': kecamatan,
      'id_kecamatan': idKecamatan,
      'id_kecamatan_mc': idKecamatanMc,
      'kelurahan': kelurahan,
      'id_kelurahan': idKelurahan,
      'id_kelurahan_mc': idKelurahanMc,
      'kode_wilayah': kodeWilayah,
      'alamat': alamat,
      'rt': rt,
      'rw': rw,
      'status_keberadaan': statusKeberadaan,
      'nik': nik,
      'nama_lengkap': namaLengkap,
      'status_kawin': statusKawin,
      'jenis_kelamin': jenisKelamin,
      'tempat_lahir': tempatLahir,
      'tgl_lahir': tglLahir,
      'agama': agama,
      'pekerjaan': pekerjaan,
      'pendidikan': pendidikan,
      'gol_darah': golDarah,
      'no_akta_lahir': noAktaLahir,
      'hub_keluarga': hubKeluarga,
      'nama_ayah': namaAyah,
      'nama_ibu': namaIbu,
      'is_mbr': isMbr,
    };
  }

  // Helper untuk mendapatkan jenis kelamin dalam format yang dibutuhkan API
  String get jenisKelaminCode {
    if (jenisKelamin.toUpperCase().contains('LAKI')) {
      return 'laki-laki';
    } else if (jenisKelamin.toUpperCase().contains('PEREMPUAN')) {
      return 'perempuan';
    }
    return jenisKelamin.toLowerCase();
  }
}
