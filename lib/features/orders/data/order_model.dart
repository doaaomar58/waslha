enum OrderStatus {
  awaitingPayment,
  preparing,
  delivering,
  delivered,
  cancelled,
}

enum DeliveryType {
  normal,
  urgent,
}

class Order {
  final String id;
  final String code;
  final String customerName;
  final String customerPhone;
  final int amount;
  final DeliveryType deliveryType;
  final OrderStatus status;
  final DateTime createdAt;
  final String? customerId;
  final String? driverId;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? driverName;
  final String? driverPhone;

  const Order({
    required this.id,
    required this.code,
    required this.customerName,
    required this.customerPhone,
    required this.amount,
    required this.deliveryType,
    required this.status,
    required this.createdAt,
    this.customerId,
    this.driverId,
    this.address,
    this.latitude,
    this.longitude,
    this.driverName,
    this.driverPhone,
    
  });

    bool get canBePaid => status == OrderStatus.awaitingPayment;
}
