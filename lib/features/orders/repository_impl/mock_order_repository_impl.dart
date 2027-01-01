import 'dart:async';

import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/repository_impl/order_repository_impl.dart';

class MockOrderRepositoryImpl extends OrderRepositoryImpl {
  static final List<Order> orders = [
    mockOrder('TKA-4821', 'ليلى', 45000, OrderStatus.delivering, 1, 'أحمد'),
    mockOrder('TKA-4830', 'نور', 67500, OrderStatus.preparing, 3),
    mockOrder('TKA-4825', 'سلمى', 18500, OrderStatus.awaitingPayment, 30),
    mockOrder('TKA-4819', 'سارة', 20000, OrderStatus.delivered, 48, 'أحمد'),
  ];

  static final StreamController<List<Order>> controller =
  StreamController<List<Order>>.broadcast();

  static Order mockOrder(
      String code,
      String name,
      int amount,
      OrderStatus status,
      int hoursAgo, [
        String? driverName,
      ]) {
    return Order(
      id: code,
      code: code,
      customerName: name,
      customerPhone: '0900000000',
      amount: amount,
      deliveryType: DeliveryType.normal,
      status: status,
      createdAt: DateTime.now().subtract(Duration(hours: hoursAgo)),
      address: 'المالكي، شارع 6',
      driverId: driverName == null ? null : 'd1',
      driverName: driverName,
    );
  }

  static void replace(String id, {OrderStatus? status, String? driverName}) {
    final index = orders.indexWhere((order) => order.id == id);
    final old = orders[index];
    orders[index] = mockOrder(
      old.code,
      old.customerName,
      old.amount,
      status ?? old.status,
      DateTime.now().difference(old.createdAt).inHours,
      driverName ?? old.driverName,
    );
    controller.add(List.of(orders));
  }

  @override
  Stream<List<Order>> watchOrders() async* {
    yield List.of(orders);
    yield* controller.stream;
  }

  @override
  Future<void> updateStatus(String id, OrderStatus status) async =>
      replace(id, status: status);

  @override
  Future<Order> createOrder({
    required String name,
    required String phone,
    required String amount,
    required bool isUrgent,
  }) async {
    final order = mockOrder(
      'TKA-${4900 + orders.length}',
      name,
      int.tryParse(amount) ?? 0,
      OrderStatus.awaitingPayment,
      0,
    );
    orders.add(order);
    controller.add(List.of(orders));
    return order;
  }
}