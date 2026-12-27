import 'package:waslha/features/driver/data/driver_route.dart';

sealed class RouteState {}

final class RouteLoading extends RouteState {}

final class RouteSuccess extends RouteState {
  final DriverRoute route;
  RouteSuccess(this.route);
}

final class RouteFailure extends RouteState {
  final String message;
  RouteFailure(this.message);
}