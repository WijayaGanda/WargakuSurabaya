import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../utils/app_theme.dart';
import '../../utils/map_widget_utils.dart';

class MapWidget extends StatelessWidget {
  final dynamic detail;

  const MapWidget({
    super.key,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    // Parse koordinat dari string "lat, lng"
    if (detail.koordinat.isEmpty) {
      return const SizedBox.shrink();
    }

    try {
      final koordinatParts = detail.koordinat.split(',');
      if (koordinatParts.length != 2) {
        return const SizedBox.shrink();
      }

      final double lat = double.parse(koordinatParts[0].trim());
      final double lng = double.parse(koordinatParts[1].trim());

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Lokasi di Peta',
            style: TextStyle(
              fontSize: 13,
              color: AppTheme.grey,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            height: 200,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: LatLng(lat, lng),
                  zoom: 16.0,
                ),
                markers: {
                  Marker(
                    markerId: const MarkerId('pengaduan_location'),
                    position: LatLng(lat, lng),
                    infoWindow: InfoWindow(
                      title: 'Lokasi Pengaduan',
                      snippet: '${detail.kelurahan}, ${detail.kecamatan}',
                    ),
                  ),
                },
                mapType: MapType.normal,
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                scrollGesturesEnabled: true,
                zoomGesturesEnabled: true,
                tiltGesturesEnabled: true,
                rotateGesturesEnabled: true,
                compassEnabled: true,
                mapToolbarEnabled: false,
              ),
            ),
          ),
          // Tombol Share dan Buka Maps menggunakan utility
          MapWidgetUtils.buildMapActionButtons(
            context: context,
            lat: lat,
            lng: lng,
            detail: detail,
          ),
        ],
      );
    } catch (e) {
      return const SizedBox.shrink();
    }
  }
}
