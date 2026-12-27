import 'package:waslha/features/orders/data/order_model.dart';

class DriverMockData {
  static final String driverName = 'أحمد';
  static final int offerSeconds = 252;

  static final List<Order> route = [
    _order('1', 'TKA-4821', 'ليلى', 45000),
    _order('2', 'TKA-4822', 'خالد', 38000),
    _order('3', 'TKA-4819', 'سارة', 20000),
  ];

  static final Set<String> paidOrderIds = {'2'};

  static final Order offer = _order('4', 'TKA-4830', 'نور', 67500);
  static final String offerFrom = 'مستودع المزة';
  static final String offerTo = 'المالكي';
  static final String offerDetails = 'المسافة 3.1 كم · التسليم خلال ساعتين';

  static Order _order(String id, String code, String name, int amount) {
    return Order(
      id: id,
      code: code,
      customerName: name,
      customerPhone: '+96390000000$id',
      amount: amount,
      deliveryType: id == '4' ? DeliveryType.urgent : DeliveryType.normal,
      status: OrderStatus.preparing,
      createdAt: DateTime(2026, 12, 26, 9),
    );
  }
  static final String warehouseName = 'مستودع المزة';
  static final (double, double) warehouse = (33.5047, 36.2436);

  static final Map<String, (String, double, double)> places = {
    '1': ('المالكي', 33.5180, 36.2790),
    '2': ('الشعلان', 33.5165, 36.2905),
    '3': ('المهاجرين', 33.5270, 36.2830),
    '4': ('المالكي', 33.5200, 36.2760),
  };
  static final List<String> differenceReasons = [
    'الزبون دفع أقل',
    'ما في فكّة',
    'الزبون رفض الدفع',
  ];
}