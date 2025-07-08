class ProfileResponse {
  final bool status;
  final ProfileData? result;

  ProfileResponse({
    required this.status,
    this.result,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      status: json['status'] ?? false,
      result:
          json['result'] != null ? ProfileData.fromJson(json['result']) : null,
    );
  }

  bool get isSuccess => status == true;
}

class ProfileData {
  final int? id;
  final String? name;
  final String? email;
  final String? login;
  final String? nik;
  final String? jenisKelamin;
  final String? namaNik;
  final String? alamatNik;
  final dynamic instansiId;
  final KelurahanData? kelurahanId;
  final KecamatanData? kecamatanId;

  ProfileData({
    this.id,
    this.name,
    this.email,
    this.login,
    this.nik,
    this.jenisKelamin,
    this.namaNik,
    this.alamatNik,
    this.instansiId,
    this.kelurahanId,
    this.kecamatanId,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    return ProfileData(
      id: json['id'],
      name: json['name']?.toString(),
      email: json['email']?.toString(),
      login: json['login']?.toString(),
      nik: json['nik']?.toString(),
      jenisKelamin: json['jenis_kelamin']?.toString(),
      namaNik: json['nama_nik']?.toString(),
      alamatNik: json['alamat_nik']?.toString(),
      instansiId: json['instansi_id'],
      kelurahanId: json['kelurahan_id'] != null
          ? KelurahanData.fromJson(json['kelurahan_id'])
          : null,
      kecamatanId: json['kecamatan_id'] != null
          ? KecamatanData.fromJson(json['kecamatan_id'])
          : null,
    );
  }

  // Helper method untuk gender display
  String get genderDisplay {
    if (jenisKelamin == null) return '';
    return jenisKelamin!.toLowerCase() == 'laki-laki'
        ? 'Laki-laki'
        : 'Perempuan';
  }

  // Helper method untuk format nama dengan bintang
  String get maskedName {
    if (name == null || name!.isEmpty) return '';

    List<String> words = name!.trim().split(' ');
    if (words.isEmpty) return '';

    // Ambil kata pertama
    String firstName = words[0];

    // Jika hanya ada satu kata, return firstName saja
    if (words.length == 1) return firstName;

    // Jika ada lebih dari satu kata, tambahkan bintang untuk kata selanjutnya
    List<String> maskedWords = [firstName];
    for (int i = 1; i < words.length; i++) {
      String word = words[i];
      if (word.isNotEmpty) {
        // Ubah setiap karakter menjadi bintang kecuali spasi
        String masked = '*' * word.length;
        maskedWords.add(masked);
      }
    }

    return maskedWords.join(' ');
  }

  // Helper method untuk format alamat dengan bintang (2 kata pertama terlihat)
  String get maskedAddress {
    String address = displayAddress;
    if (address.isEmpty || address == 'Alamat tidak tersedia') return address;

    List<String> words = address.trim().split(' ');
    if (words.isEmpty) return address;

    // Jika kata kurang dari atau sama dengan 2, tampilkan semua
    if (words.length <= 2) return address;

    // Ambil 2 kata pertama
    List<String> visibleWords = words.take(2).toList();

    // Sisa kata diubah menjadi bintang
    List<String> maskedWords = [];
    for (int i = 2; i < words.length; i++) {
      String word = words[i];
      if (word.isNotEmpty) {
        // Ubah setiap karakter menjadi bintang, preserve koma dan titik
        String masked =
            word.replaceAllMapped(RegExp(r'[a-zA-Z0-9]'), (match) => '*');
        maskedWords.add(masked);
      }
    }

    return [...visibleWords, ...maskedWords].join(' ');
  }

  // Helper method untuk alamat berdasarkan alamat_nik atau fallback ke kelurahan/kecamatan
  String get displayAddress {
    // Prioritas utama: gunakan alamat_nik jika ada
    if (alamatNik != null && alamatNik!.isNotEmpty) {
      return alamatNik!;
    }

    // Fallback: gabungkan kelurahan dan kecamatan jika alamat_nik kosong
    List<String> addressParts = [];

    // Tambahkan kelurahan jika ada
    if (kelurahanId?.name != null && kelurahanId!.name!.isNotEmpty) {
      addressParts.add('Kelurahan ${kelurahanId!.name}');
    }

    // Tambahkan kecamatan jika ada
    if (kecamatanId?.name != null && kecamatanId!.name!.isNotEmpty) {
      addressParts.add('Kecamatan ${kecamatanId!.name}');
    }

    // Tambahkan kota dan provinsi default jika ada bagian alamat
    if (addressParts.isNotEmpty) {
      addressParts.add('Kota Surabaya');
      addressParts.add('Jawa Timur');
      return addressParts.join(', ');
    }

    // Default jika tidak ada data alamat sama sekali
    return 'Alamat tidak tersedia';
  }
}

class KelurahanData {
  final int? id;
  final String? name;

  KelurahanData({
    this.id,
    this.name,
  });

  factory KelurahanData.fromJson(Map<String, dynamic> json) {
    return KelurahanData(
      id: json['id'],
      name: json['name']?.toString(),
    );
  }
}

class KecamatanData {
  final int? id;
  final String? name;

  KecamatanData({
    this.id,
    this.name,
  });

  factory KecamatanData.fromJson(Map<String, dynamic> json) {
    return KecamatanData(
      id: json['id'],
      name: json['name']?.toString(),
    );
  }
}
