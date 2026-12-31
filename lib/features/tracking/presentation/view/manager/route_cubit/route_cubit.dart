import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:waslha/features/tracking/presentation/view/manager/route_cubit/route_state.dart';
import 'package:waslha/features/tracking/repository/route_repository.dart';

class RouteCubit extends Cubit<RouteState> {
  final RouteRepository _repository;

  RouteCubit(this._repository) : super(RouteLoading());

  Future<void> loadRoute(LatLng start, LatLng end) async {
    final points = await _repository.getRoadRoute(start, end);
    if (!isClosed) {
      emit(RouteLoaded(points));
    }
  }
}