class Kategori {
  final String id;
  final String nama;

  Kategori({required this.id, required this.nama});

  factory Kategori.fromJson(Map<String, dynamic> json) {
    return Kategori(
      id: json['id_category_event'].toString(),
      nama: json['nama_category_event'],
    );
  }
}
