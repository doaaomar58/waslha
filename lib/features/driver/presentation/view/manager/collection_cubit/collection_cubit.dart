import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/driver/data/driver_collection.dart';
import 'package:waslha/features/driver/presentation/view/manager/collection_cubit/collection_state.dart';
import 'package:waslha/features/driver/repository/driver_repository.dart';

class CollectionCubit extends Cubit<CollectionState> {
  final DriverRepository _repository;
  final String driverId;
  late final StreamSubscription<DriverCollection> _subscription;

  CollectionCubit(this._repository, this.driverId) : super(CollectionLoading()) {

    _subscription = _repository.watchCollection(driverId).listen(
          (collection) => emit(CollectionSuccess(collection)),
      onError: (error) => emit(CollectionFailure(error.toString())),
    );
  }

  Future<void> confirmDelivery(String orderId) =>
      _run(() => _repository.confirmDelivery(orderId));

  Future<void> confirmCash(String orderId, int amount) =>
      _run(() => _repository.confirmCashCollected(orderId, amount));

  Future<void> confirmNotDelivered(String orderId) =>
      _run(() => _repository.confirmNotDelivered(orderId)); 

  Future<void> reportDifference(String orderId, int amount, String reason) =>
      _run(() => _repository.reportCashDifference(orderId, amount, reason));

  Future<void> handover() => _run(() => _repository.handoverCash(driverId));

  Future<void> _run(Future<void> Function() action) async {
    try {
      await action();
    } catch (e) {
      emit(CollectionFailure(e.toString()));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}