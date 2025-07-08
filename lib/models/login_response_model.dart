class LoginResponse {
  final bool status;
  final String message;
  final int statusCode;
  final String? tokenMedcen;
  final dynamic data; // Can be either String (URL) or Map (user data)
  final dynamic verifyEmail; // Bisa String, bool, atau null

  LoginResponse({
    required this.status,
    required this.message,
    required this.statusCode,
    this.tokenMedcen,
    this.data,
    this.verifyEmail,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      statusCode: json['statusCode'] ?? 0,
      tokenMedcen: json['tokenMedcen'],
      data: json['data'],
      verifyEmail: json['verifemail'],
    );
  }

  // Helper methods
  bool get isSuccess => status && statusCode == 200;
  bool get needsProfileUpdate =>
      status &&
      statusCode == 403 &&
      message.toLowerCase().contains('redirect to webview') &&
      data is String;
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

  // Helper untuk cek apakah perlu verifikasi email (status code 403 tapi bukan profile update)
  bool get needsEmailVerification =>
      status && statusCode == 403 && !needsProfileUpdate;

  // Helper untuk mendapatkan URL verifikasi email
  String? get verificationUrl =>
      verifyEmail is String ? verifyEmail as String : null;
}
