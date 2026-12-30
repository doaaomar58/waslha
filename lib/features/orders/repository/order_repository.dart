import 'package:waslha/features/orders/data/order_model.dart';

abstract class OrderRepository {
  Stream<List<Order>> watchOrders();

  Future<Order?> getOrderByCode(String code);

  Future<void> addOrder(Order order);

  Future<void> updateStatus(String id, OrderStatus status);

  Stream<List<Order>> watchAvailableOrders();

  Future<void> claimOrder(String id);
}
