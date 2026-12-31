import 'package:latlong2/latlong.dart';

abstract class RouteRepository {
  Future<List<LatLng>> getRoadRoute(LatLng start, LatLng end);
}