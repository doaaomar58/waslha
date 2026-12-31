import 'package:waslha/features/payment/data/payments_overview.dart';

abstract class PaymentRepository {
  Future<String> startElectronicPayment(String orderId, int amount);

  Future<void> refundOrder(String orderId, int amount);

  Stream<PaymentsOverview> watchOverview();

  Future<void> confirmCashReceived(String driverId);

  Future<void> createCashPayment(String orderId, int amount);
}
