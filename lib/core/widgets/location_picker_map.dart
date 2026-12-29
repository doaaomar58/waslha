import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';

class LocationPickerMap extends StatelessWidget {
  const LocationPickerMap({
    super.key,
    required this.initialLocation,
    required this.onLocationChanged,
  });

  final LatLng initialLocation;
  final void Function(LatLng location) onLocationChanged;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: initialLocation,
            initialZoom: 15,
            onPositionChanged: (camera, hasGesture) {
              onLocationChanged(camera.center);
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.waslha.waslha',
            ),
            RichAttributionWidget(
             attributions: [
               TextSourceAttribution('OpenStreetMap contributors'),
                          ],
            ),
          ],
        ),
        const IgnorePointer(
          child: Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 48),
              child: Icon(Icons.location_pin, size: 48, color: AppColors.orange),
            ),
          ),
        ),
      ],
    );
  }
}