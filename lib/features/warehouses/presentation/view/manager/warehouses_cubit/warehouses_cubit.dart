import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/warehouses/data/warehouse_summary.dart';
import 'package:waslha/features/warehouses/presentation/view/manager/warehouses_cubit/warehouses_state.dart';
import 'package:waslha/features/warehouses/repository/warehouse_repository.dart';

class WarehousesCubit extends Cubit<WarehousesState> {
  final WarehouseRepository _repository;
  late final StreamSubscription<List<WarehouseSummary>> _subscription;

  WarehousesCubit(this._repository) : super(WarehousesLoading()) {
    _subscription = _repository.watchSummaries().listen(
          (items) => emit(WarehousesSuccess(items)),
      onError: (error) => emit(WarehousesFailure(error.toString())),
    );
  }

  Future<bool> create(
      String name,
      String address,
      double latitude,
      double longitude,
      ) async {
    try {
      await _repository.createWarehouse(name, address, latitude, longitude);
      return true;
    } catch (e) {
      emit(WarehousesFailure(e.toString()));
      return false;
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}