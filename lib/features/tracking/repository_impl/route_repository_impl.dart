import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:waslha/features/tracking/repository/route_repository.dart';

class RouteRepositoryImpl implements RouteRepository {
  @override
   Future<List<LatLng>> getRoadRoute(List<LatLng> stops) async {
    final path = stops
        .map((stop) => '${stop.longitude},${stop.latitude}')
        .join(';');
    final url = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/$path'
      '?overview=full&geometries=geojson',
    );
    try {
      final response = await http
          .get(url, headers: {'User-Agent': 'com.waslha.waslha'})
          .timeout(Duration(seconds: 10));
      final data = jsonDecode(response.body);
      final List coordinates = data['routes'][0]['geometry']['coordinates'];
      return [
        for (final point in coordinates)
          LatLng(point[1].toDouble(), point[0].toDouble()),
      ];
    } catch (_) {
      return stops;
    }
  }
}