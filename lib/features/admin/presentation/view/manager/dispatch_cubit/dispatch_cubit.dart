import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/admin/repository/admin_repository.dart';
import 'package:waslha/features/auth/data/app_user.dart';

sealed class DispatchState {}

final class DispatchLoading extends DispatchState {}

final class DispatchSuccess extends DispatchState {
  final List<AppUser> drivers;
  DispatchSuccess(this.drivers);
}

final class DispatchFailure extends DispatchState {
  final String message;
  DispatchFailure(this.message);
}

class DispatchCubit extends Cubit<DispatchState> {
  final AdminRepository _repository;
  late final StreamSubscription<List<AppUser>> _subscription;

  DispatchCubit(this._repository) : super(DispatchLoading()) {
    _subscription = _repository.watchDrivers().listen(
          (drivers) => emit(DispatchSuccess(drivers)),
      onError: (error) => emit(DispatchFailure(error.toString())),
    );
  }

  Future<void> assign(List<String> orderIds, String driverId) async {
    try {
      await _repository.assignOrders(orderIds, driverId);
    } catch (e) {
      emit(DispatchFailure(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}