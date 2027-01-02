import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/widgets/tracking_map.dart';
import 'package:waslha/features/tracking/presentation/view/manager/route_cubit/route_cubit.dart';
import 'package:waslha/features/tracking/presentation/view/manager/route_cubit/route_state.dart';
import 'package:waslha/features/tracking/repository/route_repository.dart';

class RoadRouteMap extends StatelessWidget {
  final List<Marker> markers;

  const RoadRouteMap({super.key, required this.markers});

  @override
  Widget build(BuildContext context) {
    if (markers.length < 2) {
      return TrackingMap(markers: markers);
    }
    return BlocProvider(
      create: (context) => RouteCubit(context.read<RouteRepository>())
        ..loadRoute([for (final marker in markers) marker.point]),      child: BlocBuilder<RouteCubit, RouteState>(
        builder: (context, state) => TrackingMap(
          markers: markers,
          routePoints: state is RouteLoaded ? state.points : null,
        ),
      ),
    );
  }
}