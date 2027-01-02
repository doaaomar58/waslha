import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/data/orders_board.dart';
import 'package:waslha/features/orders/presentation/view/manager/orders_board_cubit/orders_board_state.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class OrdersBoardCubit extends Cubit<OrdersBoardState> {
  final OrderRepository _repository;
  StreamSubscription<OrdersBoard>? _subscription;

  OrdersBoardCubit(this._repository) : super(OrdersBoardLoading());

  void watch(OrdersFilter filter) {
    _subscription?.cancel();
    _subscription = _repository.watchBoard(filter).listen(
          (board) => emit(OrdersBoardSuccess(board)),
      onError: (error) => emit(OrdersBoardFailure('تعذّر تحميل الطلبات')),
    );
  }

  Future<void> cancelOrder(String id) async {
    try {
      await _repository.updateStatus(id, OrderStatus.cancelled);
    } catch (e) {
      emit(OrdersBoardFailure('تعذّر إلغاء الطلب'));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}