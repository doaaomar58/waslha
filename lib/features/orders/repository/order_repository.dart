import 'package:waslha/features/orders/data/order_model.dart';

import '../data/order_alert.dart';
import '../data/orders_board.dart';

abstract class OrderRepository {
  Stream<List<Order>> watchOrders();

  Future<Order?> getOrderByCode(String code);

  Future<void> addOrder(Order order);

  Future<void> updateStatus(String id, OrderStatus status);

  Stream<List<Order>> watchAvailableOrders();

  Future<void> claimOrder(String id);

    Future<void> saveDelivery({
    required String orderId,
    required DeliveryType deliveryType,
    required String address,
    required String note,
    required double latitude,
    required double longitude,
  });

  Future<(double, double)> getCurrentLocation();
  Stream<OrdersBoard> watchBoard(OrdersFilter filter);
  Future<Order> createOrder({
    required String name,
    required String phone,
    required String amount,
    required bool isUrgent,
  });

  Stream<List<OrderAlert>> watchAttention();

  Stream<List<OrderAlert>> watchAlerts();
}
