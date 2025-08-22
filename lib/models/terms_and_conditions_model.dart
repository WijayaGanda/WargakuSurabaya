class TermsAndConditionsModel {
  final int id;
  final String title;
  final String content;
  final String version;
  final DateTime createdAt;
  final DateTime? updatedAt;

  // Additional fields for new API response
  final int? idMTampilan;
  final String? jenisTampilan;

  TermsAndConditionsModel({
    required this.id,
    required this.title,
    required this.content,
    required this.version,
    required this.createdAt,
    this.updatedAt,
    this.idMTampilan,
    this.jenisTampilan,
  });

  factory TermsAndConditionsModel.fromJson(Map<String, dynamic> json) {
    // Handle both old and new API response formats
    if (json.containsKey('id_m_tampilan')) {
      // New API format for kebijakan privasi
      return TermsAndConditionsModel(
        id: json['id_m_tampilan'] ?? 0,
        title: json['judul_tampilan'] ?? '',
        content: json['isi_tampilan'] ?? '',
        version: '1.0', // Default version for new format
        createdAt:
            DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.tryParse(json['updated_at'])
            : null,
        idMTampilan: json['id_m_tampilan'],
        jenisTampilan: json['jenis_tampilan'],
      );
    } else {
      // Old API format
      return TermsAndConditionsModel(
        id: json['id'] ?? 0,
        title: json['title'] ?? '',
        content: json['content'] ?? '',
        version: json['version'] ?? '1.0',
        createdAt:
            DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
        updatedAt: json['updated_at'] != null
            ? DateTime.tryParse(json['updated_at'])
            : DateTime.now(),
      );
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'version': version,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'id_m_tampilan': idMTampilan,
      'jenis_tampilan': jenisTampilan,
    };
  }
}

class TermsAndConditionsResponse {
  final bool success;
  final String message;
  final TermsAndConditionsModel? data;

  TermsAndConditionsResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory TermsAndConditionsResponse.fromJson(Map<String, dynamic> json) {
    return TermsAndConditionsResponse(
      success: json['status'] == true || json['success'] == true,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? TermsAndConditionsModel.fromJson(json['data'])
          : null,
    );
  }
}
