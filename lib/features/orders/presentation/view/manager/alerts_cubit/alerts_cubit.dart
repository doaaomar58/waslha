import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/orders/data/order_alert.dart';

sealed class AlertsState {}

final class AlertsLoading extends AlertsState {}

final class AlertsSuccess extends AlertsState {
  final List<OrderAlert> items;
  AlertsSuccess(this.items);
}

final class AlertsFailure extends AlertsState {
  final String message;
  AlertsFailure(this.message);
}

class AlertsCubit extends Cubit<AlertsState> {
  late final StreamSubscription<List<OrderAlert>> _subscription;

  AlertsCubit(Stream<List<OrderAlert>> alerts) : super(AlertsLoading()) {
    _subscription = alerts.listen(
          (items) => emit(AlertsSuccess(items)),
      onError: (error) => emit(AlertsFailure('تعذّر التحميل')),
    );
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}