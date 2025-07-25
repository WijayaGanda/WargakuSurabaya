import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'share_utils.dart';

class MapWidgetUtils {
  // Method untuk membuat tombol share dan buka maps
  static Widget buildMapActionButtons({
    required BuildContext context,
    required double lat,
    required double lng,
    required dynamic detail,
  }) {
    return Column(
      children: [
        const SizedBox(height: 12),
        // Tombol Share dan Buka Maps
        Row(
          children: [
            // Tombol Share ke WhatsApp
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => ShareUtils.shareLocationToWhatsApp(
                    context, lat, lng, detail),
                icon: const Icon(Icons.share, size: 16),
                label: const Text(
                  'WhatsApp',
                  style: TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366), // WhatsApp green
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Tombol Share ke Telegram
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => ShareUtils.shareLocationToTelegram(
                    context, lat, lng, detail),
                icon: const Icon(Icons.telegram, size: 16),
                label: const Text(
                  'Telegram',
                  style: TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0088CC), // Telegram blue
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            // Tombol Buka di Google Maps
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => ShareUtils.openInGoogleMaps(context, lat, lng),
                icon: const Icon(Icons.map, size: 16),
                label: const Text(
                  'Buka Maps',
                  style: TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryRed,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  // Method alternatif dengan tombol "Lebih Banyak Opsi" untuk fallback
  static Widget buildMapActionButtonsWithOptions({
    required BuildContext context,
    required double lat,
    required double lng,
    required dynamic detail,
  }) {
    return Column(
      children: [
        const SizedBox(height: 12),
        // Tombol Share dan Buka Maps
        Row(
          children: [
            // Tombol Buka di Google Maps
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => ShareUtils.openInGoogleMaps(context, lat, lng),
                icon: const Icon(Icons.map, size: 16),
                label: const Text(
                  'Buka Maps',
                  style: TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4285F4),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            // Tombol Share dengan Options
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                onPressed: () => ShareUtils.showSharingOptions(context, lat, lng, detail),
                icon: const Icon(Icons.share, size: 16),
                label: const Text(
                  'Bagikan',
                  style: TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryRed,
                  foregroundColor: Colors.white,
                  elevation: 2,
                  padding:
                      const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
