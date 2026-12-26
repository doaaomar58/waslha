import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/driver/data/driver_route.dart';
import 'package:waslha/features/driver/presentation/view/manager/route_cubit/route_state.dart';
import 'package:waslha/features/driver/repository/driver_repository.dart';

class RouteCubit extends Cubit<RouteState> {
  final DriverRepository _repository;
  final String driverId;
  late final StreamSubscription<DriverRoute> _subscription;

  RouteCubit(this._repository, this.driverId) : super(RouteLoading()) {
    _subscription = _repository.watchDriverRoute(driverId).listen(
          (route) => emit(RouteSuccess(route)),
      onError: (error) => emit(RouteFailure(error.toString())),
    );
  }
  Future<void> navigateToCurrent() =>
      _run(() => _repository.navigateToCurrent(driverId));

  Future<void> toggleParcel(String orderId) =>
      _run(() => _repository.toggleParcel(orderId));

  Future<void> confirmPickup() =>
      _run(() => _repository.confirmWarehousePickup(driverId));

  Future<void> call(String phone) =>
      _run(() => _repository.callCustomer(phone));

  Future<void> whatsapp(String phone) =>
      _run(() => _repository.openWhatsapp(phone));

  Future<void> navigate(double latitude, double longitude) =>
      _run(() => _repository.navigateTo(latitude, longitude));

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      emit(RouteFailure(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}