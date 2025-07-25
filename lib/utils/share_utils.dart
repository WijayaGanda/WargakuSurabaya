import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

class ShareUtils {
  // Method untuk share lokasi ke WhatsApp
  static Future<void> shareLocationToWhatsApp(
    BuildContext context,
    double lat,
    double lng,
    dynamic detail,
  ) async {
    final message = 'Pengaduan: ${detail.keluhan}\n'
        'Kecamatan: ${detail.kecamatan}\n'
        'Kelurahan: ${detail.kelurahan}\n'
        'Google Maps: https://maps.google.com/?q=$lat,$lng';

    // Coba URL skema WhatsApp terlebih dahulu
    final whatsappSchemeUrl =
        'whatsapp://send?text=${Uri.encodeComponent(message)}';

    try {
      if (await canLaunchUrl(Uri.parse(whatsappSchemeUrl))) {
        await launchUrl(Uri.parse(whatsappSchemeUrl),
            mode: LaunchMode.externalApplication);
        return;
      }
    } catch (e) {
      debugPrint('WhatsApp scheme failed: $e');
    }

    // Fallback ke web WhatsApp
    final whatsappWebUrl =
        'https://wa.me/?text=${Uri.encodeComponent(message)}';

    try {
      if (await canLaunchUrl(Uri.parse(whatsappWebUrl))) {
        await launchUrl(Uri.parse(whatsappWebUrl),
            mode: LaunchMode.externalApplication);
        return;
      }
    } catch (e) {
      debugPrint('WhatsApp web failed: $e');
    }

    // Jika semua gagal, tampilkan pesan error
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'WhatsApp tidak tersedia. Pastikan WhatsApp terinstall di perangkat Anda.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  // Method untuk share lokasi ke Telegram
  static Future<void> shareLocationToTelegram(
    BuildContext context,
    double lat,
    double lng,
    dynamic detail,
  ) async {
    final message = 'Pengaduan: ${detail.keluhan}\n'
        'Kecamatan: ${detail.kecamatan}\n'
        'Kelurahan: ${detail.kelurahan}\n'
        'Google Maps: https://maps.google.com/?q=$lat,$lng';

    // Coba URL skema Telegram terlebih dahulu
    final telegramSchemeUrl = 'tg://msg?text=${Uri.encodeComponent(message)}';

    try {
      if (await canLaunchUrl(Uri.parse(telegramSchemeUrl))) {
        await launchUrl(Uri.parse(telegramSchemeUrl),
            mode: LaunchMode.externalApplication);
        return;
      }
    } catch (e) {
      debugPrint('Telegram scheme failed: $e');
    }

    // Fallback ke web Telegram
    final telegramWebUrl =
        'https://t.me/share/url?url=${Uri.encodeComponent('https://maps.google.com/?q=$lat,$lng')}&text=${Uri.encodeComponent(message)}';

    try {
      if (await canLaunchUrl(Uri.parse(telegramWebUrl))) {
        await launchUrl(Uri.parse(telegramWebUrl),
            mode: LaunchMode.externalApplication);
        return;
      }
    } catch (e) {
      debugPrint('Telegram web failed: $e');
    }

    // Jika semua gagal, tampilkan pesan error
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Telegram tidak tersedia. Pastikan Telegram terinstall di perangkat Anda.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  // Method untuk membuka lokasi di Google Maps
  static Future<void> openInGoogleMaps(
    BuildContext context,
    double lat,
    double lng,
  ) async {
    // Langsung buka Google Maps tanpa navigation mode (hanya menampilkan lokasi)
    final googleMapsUrl = 'https://maps.google.com/?q=$lat,$lng';

    try {
      if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
        await launchUrl(Uri.parse(googleMapsUrl),
            mode: LaunchMode.externalApplication);
        return;
      }
    } catch (e) {
      debugPrint('Google Maps failed: $e');
    }

    // Fallback dengan geo scheme (menampilkan lokasi, bukan navigation)
    final geoUrl = 'geo:$lat,$lng?q=$lat,$lng';

    try {
      if (await canLaunchUrl(Uri.parse(geoUrl))) {
        await launchUrl(Uri.parse(geoUrl),
            mode: LaunchMode.externalApplication);
        return;
      }
    } catch (e) {
      debugPrint('Geo scheme failed: $e');
    }

    // Jika semua gagal, tampilkan pesan error
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'Tidak dapat membuka peta. Pastikan Google Maps terinstall atau browser tersedia.'),
          duration: Duration(seconds: 3),
        ),
      );
    }
  }

  // Method fallback untuk copy pesan ke clipboard
  static Future<void> copyLocationToClipboard(
    BuildContext context,
    double lat,
    double lng,
    dynamic detail,
  ) async {
    final message = 'Pengaduan: ${detail.keluhan}\n'
        'Kecamatan: ${detail.kecamatan}\n'
        'Kelurahan: ${detail.kelurahan}\n'
        'Google Maps: https://maps.google.com/?q=$lat,$lng';

    await Clipboard.setData(ClipboardData(text: message));

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lokasi berhasil disalin ke clipboard'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // Method untuk menampilkan dialog dengan pilihan sharing
  static void showSharingOptions(
    BuildContext context,
    double lat,
    double lng,
    dynamic detail,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.share, color: Color(0xFF25D366)),
                title: const Text('WhatsApp'),
                onTap: () {
                  Navigator.pop(context);
                  shareLocationToWhatsApp(context, lat, lng, detail);
                },
              ),
              ListTile(
                leading: const Icon(Icons.telegram, color: Color(0xFF0088CC)),
                title: const Text('Telegram'),
                onTap: () {
                  Navigator.pop(context);
                  shareLocationToTelegram(context, lat, lng, detail);
                },
              ),
              ListTile(
                leading: const Icon(Icons.map, color: Color(0xFF4285F4)),
                title: const Text('Buka di Google Maps'),
                onTap: () {
                  Navigator.pop(context);
                  openInGoogleMaps(context, lat, lng);
                },
              ),
              ListTile(
                leading: const Icon(Icons.copy, color: Colors.grey),
                title: const Text('Salin ke Clipboard'),
                onTap: () {
                  Navigator.pop(context);
                  copyLocationToClipboard(context, lat, lng, detail);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
