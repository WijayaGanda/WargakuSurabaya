import 'package:flutter/services.dart';

class AppAssets {
  // Images
  static const String _imagesPath = 'assets/images/';
  static const String _iconsPath = 'assets/icons/';

  // Logo Assets
  static const String logo = '${_imagesPath}logo.png';
  static const String logoWhite = '${_imagesPath}logo_white.png';
  static const String logoTransparent = '${_imagesPath}logo_transparent.png';

  // App Icons
  static const String appIcon = '${_iconsPath}app_icon.png';

  // Method to check if asset exists
  static Future<bool> assetExists(String assetPath) async {
    try {
      await rootBundle.load(assetPath);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Get appropriate logo based on theme
  static String getLogoForTheme({bool isDark = false}) {
    if (isDark) {
      return logoWhite;
    }
    return logo;
  }
}
