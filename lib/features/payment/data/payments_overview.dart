import 'package:waslha/features/payment/data/payment_model.dart';

class DriverCash {
  final String driverId;
  final String driverName;
  final int amount;
  final int ordersCount;

  const DriverCash({
    required this.driverId,
    required this.driverName,
    required this.amount,
    required this.ordersCount,
  });
}

class PaymentRecord {
  final Payment payment;
  final String customerName;

  const PaymentRecord({required this.payment, required this.customerName});
}

class PaymentsOverview {
  final int todayTotal;
  final int electronicTotal;
  final int cashWithDrivers;
  final List<DriverCash> pendingCash;
  final List<PaymentRecord> recent;

  const PaymentsOverview({
    required this.todayTotal,
    required this.electronicTotal,
    required this.cashWithDrivers,
    required this.pendingCash,
    required this.recent,
  });
}