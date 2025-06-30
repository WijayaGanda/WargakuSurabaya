class AppApi {
  final String id;
  final String applicationcategoriesid;
  final String namecategories;
  final String iconcategories;
  final String nameapp;
  final String image;
  final String authurl;
  final String description;
  final String homeurl;

  AppApi({
    required this.id,
    required this.applicationcategoriesid,
    required this.namecategories,
    required this.iconcategories,
    required this.nameapp,
    required this.image,
    required this.authurl,
    required this.description,
    required this.homeurl,
  });

  factory AppApi.fromJson(Map<String, dynamic> json) {
    final kategoriList = json['name_categories'];
    final kategori =
        (kategoriList is List && kategoriList.isNotEmpty)
            ? kategoriList[0]
            : null;

    return AppApi(
      id: json['id'].toString(),
      applicationcategoriesid:
          json['application_categories_id']?.toString() ?? '',
      namecategories: json['name_categories'] ?? '',
      iconcategories: json['icon_categories'] ?? '',
      nameapp: json['name_applications']?.toString() ?? '',
      image:
          json['image'] != null
              ? 'https://api-mc.surabaya.go.id/storage/applications/${json['image']}'
              : 'https://via.placeholder.com/40', // placeholder atau default image
      authurl: json['auth_url'] ?? '',
      description: json['description'] ?? '',
      homeurl: json['home_url'] ?? '',
    );
  }
}
