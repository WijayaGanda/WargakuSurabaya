class PrivacyUtils {
  /// Menyembunyikan sebagian nama dengan bintang
  /// Contoh: "John Doe Smith" -> "John *** *****"
  static String maskName(String? name) {
    if (name == null || name.isEmpty) return '-';

    final parts = name.trim().split(' ');
    if (parts.isEmpty) return '-';

    // Tampilkan hanya kata pertama, sisanya dijadikan bintang
    final firstPart = parts.first;
    final result = StringBuffer(firstPart);

    for (int i = 1; i < parts.length; i++) {
      result.write(' ');
      result.write('*' * parts[i].length);
    }

    return result.toString();
  }

  /// Menyembunyikan sebagian NIK dengan bintang
  /// Contoh: "1234567890123456" -> "1234************"
  static String maskNIK(String? nik) {
    if (nik == null || nik.isEmpty) return '-';

    final cleanNIK =
        nik.replaceAll(RegExp(r'\D'), ''); // Hapus karakter non-digit
    if (cleanNIK.length < 4) {
      return nik; // Jika kurang dari 4 digit, tampilkan apa adanya
    }

    final visible = cleanNIK.substring(0, 4);
    final hidden = '*' * (cleanNIK.length - 4);

    return visible + hidden;
  }

  /// Menyembunyikan sebagian nomor telepon dengan bintang
  /// Contoh: "081234567890" -> "0812********"
  static String maskPhone(String? phone) {
    if (phone == null || phone.isEmpty) return '-';

    final cleanPhone =
        phone.replaceAll(RegExp(r'\D'), ''); // Hapus karakter non-digit
    if (cleanPhone.length < 4) {
      return phone; // Jika kurang dari 4 digit, tampilkan apa adanya
    }

    final visible = cleanPhone.substring(0, 4);
    final hidden = '*' * (cleanPhone.length - 4);

    return visible + hidden;
  }

  /// Format email dengan menyembunyikan sebagian domain (opsional)
  /// Untuk email tetap ditampilkan normal sesuai permintaan
  static String formatEmail(String? email) {
    if (email == null || email.isEmpty) return '-';
    return email;
  }
}
