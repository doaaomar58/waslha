import 'package:latlong2/latlong.dart';

sealed class RouteState {}

class RouteLoading extends RouteState {}

class RouteLoaded extends RouteState {
  final List<LatLng> points;

  RouteLoaded(this.points);
}