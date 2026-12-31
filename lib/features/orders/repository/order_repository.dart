import 'package:waslha/features/orders/data/order_model.dart';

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
}
