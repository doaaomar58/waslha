import 'package:waslha/features/payment/data/payments_overview.dart';
import 'package:waslha/features/payment/data/payment_session.dart';
abstract class PaymentRepository {
  Future<void> startElectronicPayment(String orderId, int amount);
  
  Future<void> refundOrder(String orderId, int amount);

  Stream<PaymentsOverview> watchOverview();

  Future<void> confirmCashReceived(String driverId);

  Future<void> createCashPayment(String orderId, int amount);

    Future<PaymentSession> createElectronicPayment(String orderId, int amount);

  Future<bool> isPaymentCompleted(String transactionId, int amount);
}
