abstract class PaymentRepository {
  Future<String> startElectronicPayment(String orderId, int amount);

  Future<void> refundOrder(String orderId, int amount);
}
