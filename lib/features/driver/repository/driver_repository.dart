import 'package:waslha/features/driver/data/driver_collection.dart';
import 'package:waslha/features/driver/data/driver_home.dart';
import 'package:waslha/features/driver/data/driver_route.dart';
import 'package:waslha/features/orders/data/order_model.dart';

import '../data/driver_notification.dart';

abstract class DriverRepository {
  Stream<DriverHome> watchHome(String driverId);

  Stream<DriverRoute> watchDriverRoute(String driverId);

  Stream<DriverCollection> watchCollection(String driverId);

  Future<void> handoverCash(String driverId);

  Future<void> acceptOffer(String driverId);

  Future<void> ignoreOffer(String driverId);

  Future<void> openLocationSettings();

  Future<void> toggleParcel(String orderId);

  Future<void> confirmWarehousePickup(String driverId);

  Future<void> callCustomer(String phone);

  Future<void> openWhatsapp(String phone);

  Future<void> navigateTo(double latitude, double longitude);

  Future<void> setAvailable(String driverId, bool available);

  Stream<List<Order>> watchRoute(String driverId);

  Future<void> confirmPickup(String orderId);

  Future<void> confirmDelivery(String orderId);
 
  Future<void> confirmNotDelivered(String orderId);

  Future<void> confirmCashCollected(String orderId, int amount);

  Future<void> navigateToCurrent(String driverId);

  Future<void> reportCashDifference(
      String orderId,
      int receivedAmount,
      String reason,
      );
  Stream<List<DriverNotification>> watchNotifications(String driverId);
}