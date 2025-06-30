class KategoriApp {
  final String id;
  final String nama;

  KategoriApp({required this.id, required this.nama});

  factory KategoriApp.fromJson(Map<String, dynamic> json) {
    return KategoriApp(
      id: json['id'].toString(),
      nama: json['name'],
    );
  }
}
