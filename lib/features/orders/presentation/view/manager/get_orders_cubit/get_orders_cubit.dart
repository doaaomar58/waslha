import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/presentation/view/manager/get_orders_cubit/get_orders_state.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class GetOrdersCubit extends Cubit<GetOrdersState> {
  final OrderRepository _orderRepository;
  StreamSubscription<List<Order>>? _ordersSubscription;
  List<Order> _latestOrders = [];
  String _searchQuery = '';

  GetOrdersCubit(this._orderRepository) : super(const GetOrdersInitial());

  void watchOrders() {
    emit(const GetOrdersLoading());
    _ordersSubscription?.cancel();
    _ordersSubscription = _orderRepository.watchOrders().listen(
          (orders) {
        _latestOrders = orders;
        emit(
          GetOrdersSuccess(
            orders: _latestOrders,
            searchQuery: _searchQuery,
          ),
        );
      },
      onError: (error) {
        emit(const GetOrdersFailure('تعذّر تحميل الطلبات، جرّب مرة تانية.'));
      },
    );
  }

  void searchOrders(String query) {
    _searchQuery = query;
    if (state is GetOrdersSuccess) {
      emit(
        GetOrdersSuccess(
          orders: _latestOrders,
          searchQuery: _searchQuery,
        ),
      );
    }
  }

  @override
  Future<void> close() {
    _ordersSubscription?.cancel();
    return super.close();
  }
}