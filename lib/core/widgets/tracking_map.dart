import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';

class TrackingMap extends StatelessWidget {
  const TrackingMap({super.key, required this.markers, this.routePoints});

   final List<Marker> markers;
  final List<LatLng>? routePoints;

  @override
  Widget build(BuildContext context) {
    if (markers.isEmpty) {
      return const SizedBox();
    }

    return FlutterMap(
      options: MapOptions(
        initialCenter: markers.first.point,
        initialZoom: 13,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.waslha.waslha',
        ),
        PolylineLayer(
          polylines: [
            Polyline(
              points: routePoints ?? [for (final marker in markers) marker.point],
              strokeWidth: 4,
              color: AppColors.orange,
            ),
          ],
        ),
        MarkerLayer(markers: markers),
        RichAttributionWidget(
          attributions: [
            TextSourceAttribution('OpenStreetMap contributors'),
          ],
        ),
      ],
    );
  }
}