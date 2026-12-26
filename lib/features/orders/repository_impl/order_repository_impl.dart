import 'dart:async';

import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  final List<Order> _orders = [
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
      status: OrderStatus.delivered,
      createdAt: DateTime(2026, 12, 24, 12, 10),
    ),
    Order(
      id: '3',
      code: 'TKA-4830',
      customerName: 'نور',
      customerPhone: '+963900000003',
      amount: 67500,
      deliveryType: DeliveryType.urgent,
      status: OrderStatus.preparing,
      createdAt: DateTime(2026, 12, 25, 9, 5),
    ),
  ];

  final StreamController<List<Order>> _controller =
      StreamController<List<Order>>.broadcast();

  @override
  Stream<List<Order>> watchOrders() async* {
    yield List<Order>.of(_orders);
    yield* _controller.stream;
  }

  @override
  Future<Order?> getOrderByCode(String code) async {
    final matches = _orders.where((order) => order.code == code).toList();
    if (matches.isEmpty) {
      return null;
    }
    return matches.first;
  }

  @override
  Future<void> addOrder(Order order) async {
    _orders.add(order);
    _emit();
  }

  @override
  Future<void> updateStatus(String id, OrderStatus status) async {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index == -1) {
      throw Exception('Order not found');
    }
    final old = _orders[index];
    _orders[index] = Order(
      id: old.id,
      code: old.code,
      customerName: old.customerName,
      customerPhone: old.customerPhone,
      amount: old.amount,
      deliveryType: old.deliveryType,
      status: status,
      createdAt: old.createdAt,
    );
    _emit();
  }

  void _emit() {
    _controller.add(List<Order>.of(_orders));
  }
}
