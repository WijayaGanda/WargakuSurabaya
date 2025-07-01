import 'package:flutter/material.dart';
import '../utils/app_assets.dart';
import '../utils/app_theme.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool showBackground;
  final IconData fallbackIcon;
  final bool isWhiteVersion;

  const AppLogo({
    super.key,
    this.size = 80,
    this.iconColor,
    this.backgroundColor,
    this.showBackground = true,
    this.fallbackIcon = Icons.location_city,
    this.isWhiteVersion = false,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: AppAssets.assetExists(
        isWhiteVersion ? AppAssets.logoWhite : AppAssets.logo,
      ),
      builder: (context, snapshot) {
        Widget logoWidget;

        if (snapshot.hasData && snapshot.data == true) {
          // Use actual logo
          logoWidget = Image.asset(
            isWhiteVersion ? AppAssets.logoWhite : AppAssets.logo,
            width: size,
            height: size,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                fallbackIcon,
                size: size,
                color: iconColor ?? AppTheme.white,
              );
            },
          );
        } else {
          // Use fallback icon
          logoWidget = Icon(
            fallbackIcon,
            size: size,
            color: iconColor ?? AppTheme.white,
          );
        }

        if (showBackground) {
          return Container(
            padding: EdgeInsets.all(size * 0.25),
            decoration: BoxDecoration(
              color: backgroundColor ?? Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: size * 0.25,
                  offset: Offset(0, size * 0.125),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(size * 0.5),
              child: logoWidget,
            ),
          );
        } else {
          return logoWidget;
        }
      },
    );
  }
}

// Widget khusus untuk Splash Screen dengan fallback cerdas
class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _getAvailableLogo(),
      builder: (context, snapshot) {
        if (snapshot.hasData && snapshot.data != null) {
          // Logo tersedia, tampilkan dengan background
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(40),
              child: Image.asset(
                snapshot.data!,
                width: 80,
                height: 80,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return _defaultIcon();
                },
              ),
            ),
          );
        } else {
          // Fallback ke icon default dengan background
          return Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: _defaultIcon(),
          );
        }
      },
    );
  }

  Future<String?> _getAvailableLogo() async {
    // Coba logo_white.png terlebih dahulu
    if (await AppAssets.assetExists(AppAssets.logoWhite)) {
      return AppAssets.logoWhite;
    }
    // Kalau tidak ada, coba logo.png
    if (await AppAssets.assetExists(AppAssets.logo)) {
      return AppAssets.logo;
    }
    // Kalau tidak ada keduanya, return null untuk fallback icon
    return null;
  }

  Widget _defaultIcon() {
    return const Icon(
      Icons.location_city,
      size: 80,
      color: AppTheme.white,
    );
  }
}

// Widget untuk App Bar atau tempat lain
class AppBarLogo extends StatelessWidget {
  final double size;

  const AppBarLogo({
    super.key,
    this.size = 40,
  });

  @override
  Widget build(BuildContext context) {
    return AppLogo(
      size: size,
      showBackground: false,
      iconColor: AppTheme.primaryRed,
      fallbackIcon: Icons.location_city,
    );
  }
}
