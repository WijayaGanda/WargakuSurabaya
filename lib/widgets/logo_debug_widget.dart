import 'package:flutter/material.dart';
import '../utils/app_assets.dart';

class LogoDebugWidget extends StatelessWidget {
  const LogoDebugWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, bool>>(
      future: _checkAllLogos(),
      builder: (context, snapshot) {
        if (snapshot.hasData) {
          final results = snapshot.data!;
          return Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Logo Debug Info:',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...results.entries.map((entry) => Text(
                      '${entry.key}: ${entry.value ? "✅ Found" : "❌ Not Found"}',
                      style: TextStyle(
                        color: entry.value ? Colors.green : Colors.red,
                        fontSize: 12,
                      ),
                    )),
              ],
            ),
          );
        }
        return const CircularProgressIndicator();
      },
    );
  }

  Future<Map<String, bool>> _checkAllLogos() async {
    return {
      'logo.png': await AppAssets.assetExists(AppAssets.logo),
      'logo_white.png': await AppAssets.assetExists(AppAssets.logoWhite),
      'logo_transparent.png':
          await AppAssets.assetExists(AppAssets.logoTransparent),
    };
  }
}
