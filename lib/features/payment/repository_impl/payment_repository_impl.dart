import 'package:wasleh/features/payment/repository/payment_repository.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  @override
  Future<String> startElectronicPayment(String orderId, int amount) async {
    await Future.delayed(const Duration(seconds: 1));
    return 'https://sandbox.example.com/pay/$orderId?amount=$amount';
  }

  @override
  Future<void> refundOrder(String orderId, int amount) async {
    await Future.delayed(const Duration(seconds: 1));
  }
}
