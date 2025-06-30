class KategoriEventModel {
  final int idCategoryEvent;
  final String uuidCategoryEvent;
  final String namaCategoryEvent;

  KategoriEventModel({
    required this.idCategoryEvent,
    required this.uuidCategoryEvent,
    required this.namaCategoryEvent,
  });

  factory KategoriEventModel.fromJson(Map<String, dynamic> json) {
    return KategoriEventModel(
      idCategoryEvent: json['id_category_event'] ?? 0,
      uuidCategoryEvent: json['uuid_category_event'] ?? '',
      namaCategoryEvent: json['nama_category_event'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_category_event': idCategoryEvent,
      'uuid_category_event': uuidCategoryEvent,
      'nama_category_event': namaCategoryEvent,
    };
  }

  // Helper getters for backward compatibility
  int get id => idCategoryEvent;
  String get nama => namaCategoryEvent;
}
