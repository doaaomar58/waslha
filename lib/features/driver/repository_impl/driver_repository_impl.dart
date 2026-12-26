import 'package:waslha/features/driver/repository/driver_repository.dart';
import 'package:waslha/features/orders/data/order_model.dart';

class DriverRepositoryImpl implements DriverRepository {
  final Map<String, bool> _availability = {};

  final List<Order> _route = [
    Order(
      id: '1',
      code: 'TKA-4821',
      customerName: 'ليلى',
      customerPhone: '+963900000001',
      amount: 45000,
      deliveryType: DeliveryType.normal,
      status: OrderStatus.delivering,
      createdAt: DateTime(2026, 12, 24, 15, 40),
    ),
    Order(
      id: '2',
      code: 'TKA-4822',
      customerName: 'خالد',
      customerPhone: '+963900000002',
      amount: 38000,
      deliveryType: DeliveryType.normal,
      status: OrderStatus.preparing,
      createdAt: DateTime(2026, 12, 24, 12, 10),
    ),
  ];

  @override
  Future<void> setAvailable(String driverId, bool available) async {
    await Future.delayed(const Duration(milliseconds: 500));
    _availability[driverId] = available;
  }

  @override
  Stream<List<Order>> watchRoute(String driverId) {
    return Stream.value(List<Order>.of(_route));
  }

  @override
  Future<void> confirmPickup(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<void> confirmDelivery(String orderId) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<void> confirmCashCollected(String orderId, int amount) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<void> reportCashDifference(
    String orderId,
    int receivedAmount,
    String reason,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
