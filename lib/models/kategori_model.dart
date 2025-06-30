class KategoriModel {
  final int id;
  final String nama;
  final String? icon;
  final String? bgColor;

  KategoriModel({
    required this.id,
    required this.nama,
    this.icon,
    this.bgColor,
  });

  factory KategoriModel.fromJson(Map<String, dynamic> json) {
    return KategoriModel(
      id: json['id'] ?? 0,
      nama: json['name'] ?? '',
      icon: json['icon'],
      bgColor: json['bg_color'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': nama,
      'icon': icon,
      'bg_color': bgColor,
    };
  }
}
