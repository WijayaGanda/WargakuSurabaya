class Event {
  final String id;
  final String idEvent;
  final String organizer;
  final String address;
  final String latitude;
  final String longitude;
  final String startDate;
  final String endDate;
  final String nama;
  final String? deskripsi;
  final String thumbnail;
  final String kategoriId;
  final String kategoriNama;
  final String link;

  Event({
    required this.id,
    required this.idEvent,
    required this.organizer,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.startDate,
    required this.endDate,
    required this.nama,
    this.deskripsi,
    required this.thumbnail,
    required this.kategoriId,
    required this.kategoriNama,
    required this.link,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    final kategoriList = json['kategori'];
    final kategori =
        (kategoriList is List && kategoriList.isNotEmpty)
            ? kategoriList[0]
            : null;

    return Event(
      id: json['id'].toString(),
      idEvent: json['id_event']?.toString() ?? '',
      organizer: json['organizer'] ?? '',
      address: json['address'] ?? '',
      latitude: json['latitude']?.toString() ?? '',
      longitude: json['longitude']?.toString() ?? '',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      nama: json['agenda_indonesia'] ?? 'Tanpa Judul',
      deskripsi: json['description_indonesia'],
      thumbnail: json['event_thumbnail'] ?? '',
      link: json['link_detail_event'] ?? '',
      kategoriId: kategori != null ? kategori['id'].toString() : '',
      kategoriNama:
          kategori != null
              ? kategori['nama'] ?? 'Tidak diketahui'
              : 'Tidak diketahui',
    );
  }
}
