import 'package:wargakuv3/models/kategori_event_model.dart';

class EventModel {
  final int id;
  final String idEvent;
  final String opd;
  final String? organizer;
  final String? address;
  final String? latitude;
  final String? longitude;
  final DateTime? startDate;
  final DateTime? endDate;
  final String agendaIndonesia;
  final String? agendaInggris;
  final String? descriptionIndonesia;
  final String? descriptionInggris;
  final String? eventThumbnail;
  final String? linkDetailEvent;
  final String? color;
  final List<KategoriEventModel> kategori;

  EventModel({
    required this.id,
    required this.idEvent,
    required this.opd,
    this.organizer,
    this.address,
    this.latitude,
    this.longitude,
    this.startDate,
    this.endDate,
    required this.agendaIndonesia,
    this.agendaInggris,
    this.descriptionIndonesia,
    this.descriptionInggris,
    this.eventThumbnail,
    this.linkDetailEvent,
    this.color,
    required this.kategori,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] ?? 0,
      idEvent: json['id_event']?.toString() ?? '',
      opd: json['opd'] ?? '',
      organizer: json['organizer'],
      address: json['address'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      startDate: json['start_date'] != null 
          ? DateTime.tryParse(json['start_date']) 
          : null,
      endDate: json['end_date'] != null 
          ? DateTime.tryParse(json['end_date']) 
          : null,
      agendaIndonesia: json['agenda_indonesia'] ?? '',
      agendaInggris: json['agenda_inggris'],
      descriptionIndonesia: json['description_indonesia'],
      descriptionInggris: json['description_inggris'],
      eventThumbnail: json['event_thumbnail'],
      linkDetailEvent: json['link_detail_event'],
      color: json['color'],
      kategori: json['kategori'] != null 
          ? (json['kategori'] as List)
              .map((k) => KategoriEventModel.fromJson(k))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'id_event': idEvent,
      'opd': opd,
      'organizer': organizer,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'start_date': startDate?.toIso8601String(),
      'end_date': endDate?.toIso8601String(),
      'agenda_indonesia': agendaIndonesia,
      'agenda_inggris': agendaInggris,
      'description_indonesia': descriptionIndonesia,
      'description_inggris': descriptionInggris,
      'event_thumbnail': eventThumbnail,
      'link_detail_event': linkDetailEvent,
      'color': color,
      'kategori': kategori.map((k) => k.toJson()).toList(),
    };
  }

  // Helper getters for backward compatibility
  String get judul => agendaIndonesia;
  String? get deskripsiSingkat => descriptionIndonesia;
  String? get deskripsiLengkap => descriptionIndonesia;
  String? get urlWebsite => linkDetailEvent;
  DateTime? get tanggalMulai => startDate;
  DateTime? get tanggalSelesai => endDate;
  String? get lokasi => address;
  int? get kategoriId => kategori.isNotEmpty ? kategori.first.id : null;
  String? get namaKategori => kategori.isNotEmpty ? kategori.first.nama : null;
}
