class LoginResponse {
  final bool status;
  final String message;
  final int statusCode;
  final String? tokenMedcen;
  final dynamic data; // Can be either String (URL) or Map (user data)
  final dynamic verifyEmail; // Bisa String, bool, atau null
  final int? uidMedcen; // Tambahan uid_medcen
  final int? instansiIdMedcen; // Tambahan instansi_id_medcen

  LoginResponse({
    required this.status,
    required this.message,
    required this.statusCode,
    this.tokenMedcen,
    this.data,
    this.verifyEmail,
    this.uidMedcen,
    this.instansiIdMedcen,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    // Helper function to parse integer fields that might be string or null
    int? parseIntField(dynamic value) {
      if (value == null || value == '') return null;
      if (value is int) return value;
      if (value is String) {
        final parsed = int.tryParse(value);
        return parsed;
      }
      return null;
    }

    return LoginResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      tokenMedcen: json['tokenMedcen'],
      data: json['data'],
      verifyEmail: json['verifemail'],
      uidMedcen: parseIntField(json['uid_medcen']),
      instansiIdMedcen: parseIntField(
          json['intansi_id_medcen']), // Note: typo in API response "intansi"
    );
  }

  // Helper methods
  bool get isSuccess => status && statusCode == 200;

  bool get needsProfileUpdate =>
      message.toLowerCase().contains('redirect to webview');

  bool get hasRedirectUrl => needsProfileUpdate && data is String;
  String? get redirectUrl => hasRedirectUrl ? data as String : null;
  Map<String, dynamic>? get userData =>
      data is Map<String, dynamic> ? data as Map<String, dynamic> : null;

  // Helper untuk cek status verifikasi email
  bool get isEmailVerified {
    if (verifyEmail == null) return false;
    if (verifyEmail is bool) return verifyEmail == true;
    if (verifyEmail is String) return verifyEmail == 'true';
    return false;
  }

  // Helper untuk cek apakah perlu verifikasi email
  // StatusCode 403 dengan status true dan ada access_token
  bool get needsEmailVerification {
    // Case: Status code 403 dengan status true dan access_token
    if (statusCode == 403 && status == true && data is Map<String, dynamic>) {
      final dataMap = data as Map<String, dynamic>;
      final hasAccessToken = dataMap.containsKey('access_token');
      // debugPrint(
      //     '🔍 EmailVerification Check - StatusCode: 403, status: $status, hasAccessToken: $hasAccessToken');
      return hasAccessToken;
    }

    return false;
  }

  // Helper untuk mendapatkan URL verifikasi email
  String? get verificationUrl =>
      verifyEmail is String ? verifyEmail as String : null;
}
