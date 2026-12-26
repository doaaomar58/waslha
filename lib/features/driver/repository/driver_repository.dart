import 'package:waslha/features/orders/data/order_model.dart';

abstract class DriverRepository {
  Future<void> setAvailable(String driverId, bool available);

  Stream<List<Order>> watchRoute(String driverId);

  Future<void> confirmPickup(String orderId);

  Future<void> confirmDelivery(String orderId);

  Future<void> confirmCashCollected(String orderId, int amount);

  Future<void> reportCashDifference(
    String orderId,
    int receivedAmount,
    String reason,
  );
}
