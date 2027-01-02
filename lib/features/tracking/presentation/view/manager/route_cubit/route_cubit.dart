import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:waslha/features/tracking/presentation/view/manager/route_cubit/route_state.dart';
import 'package:waslha/features/tracking/repository/route_repository.dart';

class RouteCubit extends Cubit<RouteState> {
  final RouteRepository _repository;

  RouteCubit(this._repository) : super(RouteLoading());

  Future<void> loadRoute(List<LatLng> stops) async {
    final points = await _repository.getRoadRoute(stops);   
    if (!isClosed) {
      emit(RouteLoaded(points));
    }
  }
}