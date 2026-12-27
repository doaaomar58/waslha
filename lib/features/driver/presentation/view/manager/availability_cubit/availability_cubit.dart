import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/driver/data/driver_home.dart';
import 'package:waslha/features/driver/presentation/view/manager/availability_cubit/availability_state.dart';
import 'package:waslha/features/driver/repository/driver_repository.dart';

import '../../../../../auth/repository/auth_repository.dart';

class AvailabilityCubit extends Cubit<AvailabilityState> {
  final DriverRepository _driverRepository;
  final String driverId;
  late final StreamSubscription<DriverHome> _subscription;

  AvailabilityCubit(this._driverRepository, this.driverId)
      : super(AvailabilityLoading()) {
    _subscription = _driverRepository.watchHome(driverId).listen(
          (home) => emit(AvailabilitySuccess(home)),
      onError: (error) => emit(AvailabilityFailure(error.toString())),
    );
  }

  Future<void> setAvailable(bool available) =>
      _run(() => _driverRepository.setAvailable(driverId, available));

  Future<void> acceptOffer() =>
      _run(() => _driverRepository.acceptOffer(driverId));

  Future<void> ignoreOffer() =>
      _run(() => _driverRepository.ignoreOffer(driverId));

  Future<void> openLocationSettings() =>
      _run(_driverRepository.openLocationSettings);

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      emit(AvailabilityFailure(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
  Future<bool> signOut(AuthRepository authRepository) async {
    try {
      await _driverRepository.setAvailable(driverId, false);
      await authRepository.signOut();
      return true;
    } catch (e) {
      emit(AvailabilityFailure(e.toString()));
      return false;
    }
  }
}