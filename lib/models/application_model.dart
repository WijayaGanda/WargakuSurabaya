class ApplicationModel {
  final int id;
  final String nama;
  final String? deskripsi;
  final String? iconUrl;
  final String? homeUrl; // Ganti dari urlWebsite ke homeUrl
  final String? authUrl; // Field auth_url untuk authenticated user
  final int kategoriId;
  final String? namaKategori;
  final String? visibility;
  final String? authUrlMobile;
  final int? urutan;
  final Map<String, dynamic>? bookmark; // Field bookmark baru

  ApplicationModel({
    required this.id,
    required this.nama,
    this.deskripsi,
    this.iconUrl,
    this.homeUrl, // Ganti dari urlWebsite ke homeUrl
    this.authUrl, // Field auth_url untuk authenticated user
    required this.kategoriId,
    this.namaKategori,
    required this.visibility,
    required this.authUrlMobile,
    required this.urutan,
    this.bookmark, // Field bookmark baru
  });

  // Helper method untuk check apakah layanan di-bookmark
  bool get isBookmarked => bookmark != null;

  factory ApplicationModel.fromJson(Map<String, dynamic> json) {
    return ApplicationModel(
      id: json['id'] ?? 0,
      nama: json['name'] ??
          json['name_applications'] ??
          '', // Support both new and old format
      deskripsi: json['description'],
      iconUrl: json['image'],
      homeUrl: json['home_url'], // Field yang benar dari API
      authUrl: json['auth_url'], // Field auth_url dari API
      kategoriId: json['application_categories_id'] ?? 0,
      namaKategori: json['name_categories'],
      visibility: json['visibility'] ?? 'public',
      authUrlMobile: json['auth_url_mobile'] ?? '',
      urutan: json['id'] ?? 0, // Fallback ke id
      bookmark: json['bookmark'], // Parse field bookmark dari API
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_applications': nama,
      'description': deskripsi,
      'image': iconUrl,
      'home_url': homeUrl,
      'auth_url': authUrl,
      'application_categories_id': kategoriId,
      'name_categories': namaKategori,
      'visibility': visibility,
      'auth_url_mobile': authUrlMobile,
      'bookmark': bookmark,
    };
  }
}
