import 'dart:async';

import 'package:waslha/features/payment/data/payment_model.dart';
import 'package:waslha/features/payment/data/payments_overview.dart';
import 'package:waslha/features/payment/repository/payment_repository.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  int _receivedCash = 0;

  final List<DriverCash> _pendingCash = [
    const DriverCash(
      driverId: 'd1',
      driverName: 'سائق تجريبي',
      amount: 45000,
      ordersCount: 1,
    ),
  ];

  final List<PaymentRecord> _records = [
    const PaymentRecord(
      customerName: 'زبون تجريبي',
      payment: Payment(
        id: 'p1',
        orderId: 'TKA-0001',
        amount: 38000,
        method: PaymentMethod.electronic,
        status: PaymentStatus.paid,
      ),
    ),
    const PaymentRecord(
      customerName: 'زبون تجريبي',
      payment: Payment(
        id: 'p2',
        orderId: 'TKA-0002',
        amount: 18500,
        method: PaymentMethod.electronic,
        status: PaymentStatus.pending,
      ),
    ),
  ];

  final StreamController<PaymentsOverview> _controller =
      StreamController<PaymentsOverview>.broadcast();

  @override
  Future<String> startElectronicPayment(String orderId, int amount) async {
    await Future.delayed(const Duration(seconds: 1));
    return 'https://sandbox.example.com/pay/$orderId?amount=$amount';
  }

  @override
  Future<void> refundOrder(String orderId, int amount) async {
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Stream<PaymentsOverview> watchOverview() async* {
    yield _buildOverview();
    yield* _controller.stream;
  }

  @override
  Future<void> confirmCashReceived(String driverId) async {
    final index = _pendingCash.indexWhere((cash) => cash.driverId == driverId);
    if (index == -1) {
      throw Exception('Driver cash not found');
    }
    _receivedCash += _pendingCash[index].amount;
    _pendingCash.removeAt(index);
    _controller.add(_buildOverview());
  }

  PaymentsOverview _buildOverview() {
    var electronicTotal = 0;
    for (final record in _records) {
      final payment = record.payment;
      if (payment.method == PaymentMethod.electronic &&
          payment.status == PaymentStatus.paid) {
        electronicTotal += payment.amount;
      }
    }

    var cashWithDrivers = 0;
    for (final cash in _pendingCash) {
      cashWithDrivers += cash.amount;
    }

    return PaymentsOverview(
      todayTotal: electronicTotal + _receivedCash,
      electronicTotal: electronicTotal,
      cashWithDrivers: cashWithDrivers,
      pendingCash: List.of(_pendingCash),
      recent: List.of(_records),
    );
  }
}