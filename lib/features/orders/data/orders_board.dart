import 'package:waslha/features/orders/data/order_model.dart';

enum OrdersFilter { all, waitingDriver, onTheWay }

class OrdersBoard {
  final int awaitingPaymentCount;
  final int inProgressCount;
  final int waitingDriverCount;
  final OrdersFilter filter;
  final List<Order> orders;

  OrdersBoard({
    required this.awaitingPaymentCount,
    required this.inProgressCount,
    required this.waitingDriverCount,
    required this.filter,
    required this.orders,
  });
}