import 'package:waslha/features/orders/data/order_model.dart';

abstract class GetOrdersState {
  const GetOrdersState();
}

class GetOrdersInitial extends GetOrdersState {
  const GetOrdersInitial();
}

class GetOrdersLoading extends GetOrdersState {
  const GetOrdersLoading();
}

class GetOrdersSuccess extends GetOrdersState {
  final List<Order> orders;
  final String searchQuery;

  const GetOrdersSuccess({
    required this.orders,
    this.searchQuery = '',
  });

  List<Order> get filteredOrders {
    if (searchQuery.trim().isEmpty) return orders;
    final query = searchQuery.trim().toLowerCase();
    return orders.where((order) {
      return order.code.toLowerCase().contains(query) ||
          order.customerName.toLowerCase().contains(query);
    }).toList();
  }

  /// أحدث طلب فعّال (مو مسلّم ومو ملغي) ليظهر بقسم "الطلب الحالي"
  Order? get currentOrder {
    for (final order in filteredOrders) {
      if (order.status != OrderStatus.delivered &&
          order.status != OrderStatus.cancelled) {
        return order;
      }
    }
    return null;
  }

  /// باقي الطلبات لتظهر بقسم "آخر الطلبات"
  List<Order> get recentOrders {
    final current = currentOrder;
    if (current == null) return filteredOrders;
    return filteredOrders.where((o) => o.id != current.id).toList();
  }
}

class GetOrdersFailure extends GetOrdersState {
  final String message;

  const GetOrdersFailure(this.message);
}