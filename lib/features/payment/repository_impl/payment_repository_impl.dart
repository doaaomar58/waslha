import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:waslha/features/payment/data/payment_model.dart';
import 'package:waslha/features/payment/data/payments_overview.dart';
import 'package:waslha/features/payment/repository/payment_repository.dart';

import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:waslha/features/payment/data/payment_session.dart';
import 'package:qistass_pay/qistass_pay.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static const _serverUrl = 'http://10.10.179.9:5050';

  @override
  Future<PaymentSession> createElectronicPayment(
    String orderId,
    int amount,
  ) async {
    final data = await _post('/create-payment', {
      'order_id': orderId,
      'amount': amount,
    });
    return PaymentSession(
      url: data['redirect_url'],
      transactionId: data['transaction_id'],
    );
  }

  @override
  Future<bool> isPaymentCompleted(String transactionId, int amount) async {
    final data = await _post('/verify-payment', {
      'transaction_id': transactionId,
    });
    final record = data['payment_record'];
    return record != null &&
        record['is_paid'] == 1 &&
        record['amount'] == amount;
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http
        .post(Uri.parse('$_serverUrl$path'), body: jsonEncode(body))
        .timeout(Duration(seconds: 10));
    return jsonDecode(response.body);
  }

  @override
  Future<void> createCashPayment(String orderId, int amount) async {
    final orderDocument = _firestore.collection('orders').doc(orderId);
    final order = await orderDocument.get();
    final batch = _firestore.batch();

    batch.set(_firestore.collection('payments').doc(orderId), {
      'customerId': FirebaseAuth.instance.currentUser!.uid,
      'customerName': order.data()!['customerName'],
      'driverId': order.data()!['driverId'],
      'amount': amount,
      'method': PaymentMethod.cash.name,
      'status': PaymentStatus.pending.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(orderDocument, {'status': 'preparing'});

    await batch.commit();
  }

  @override
  Future<void> startElectronicPayment(String orderId, int amount) async {
    final session = await createElectronicPayment(orderId, amount);
    final result = await QistassPayCheckout.start(
      redirectUrl: session.url,
      callbackUrlScheme: 'waslha',
    );
    if (!result.completed ||
        !await isPaymentCompleted(session.transactionId, amount)) {
      throw Exception('Payment was not completed');
    }
    await _saveElectronicPayment(orderId, amount);
  }

  Future<void> _saveElectronicPayment(String orderId, int amount) async {
    final orderDocument = _firestore.collection('orders').doc(orderId);
    final order = await orderDocument.get();
    final batch = _firestore.batch();
    batch.set(_firestore.collection('payments').doc(orderId), {
      'customerId': FirebaseAuth.instance.currentUser!.uid,
      'customerName': order.data()!['customerName'],
      'driverId': order.data()!['driverId'],
      'amount': amount,
      'method': PaymentMethod.electronic.name,
      'status': PaymentStatus.paid.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.update(orderDocument, {'status': 'preparing'});
    await batch.commit();
  }

  @override
  Future<void> refundOrder(String orderId, int amount) async {
    throw Exception('Refund is not available yet');
  }

  @override
  Stream<PaymentsOverview> watchOverview() {
    return _firestore
        .collection('payments')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .asyncMap(_buildOverview);
  }

  @override
  Future<void> confirmCashReceived(String driverId) async {
    final snapshot = await _firestore
        .collection('payments')
        .where('driverId', isEqualTo: driverId)
        .where('method', isEqualTo: PaymentMethod.cash.name)
        .where('status', isEqualTo: PaymentStatus.collected.name)
        .get();

    if (snapshot.docs.isEmpty) {
      throw Exception('Driver cash not found');
    }

    final batch = _firestore.batch();
    for (final document in snapshot.docs) {
      batch.update(document.reference, {
        'status': PaymentStatus.received.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();
  }

  Future<PaymentsOverview> _buildOverview(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) async {
    var electronicTotal = 0;
    var receivedCash = 0;
    var cashWithDrivers = 0;
    final driverAmounts = <String, int>{};
    final driverOrders = <String, int>{};
    final records = <PaymentRecord>[];

    for (final document in snapshot.docs) {
      final data = document.data();
      final amount = ((data['collectedAmount'] ?? data['amount']) as num)
          .toInt();
      final method = PaymentMethod.values.byName(data['method'] as String);
      final status = PaymentStatus.values.byName(data['status'] as String);
      final isToday = _isToday(data['updatedAt'] as Timestamp?);

      if (status == PaymentStatus.paid && isToday) {
        electronicTotal += amount;
      }
      if (status == PaymentStatus.received && isToday) {
        receivedCash += amount;
      }
      if (status == PaymentStatus.collected) {
        final driverId = data['driverId'] as String;
        cashWithDrivers += amount;
        driverAmounts[driverId] = (driverAmounts[driverId] ?? 0) + amount;
        driverOrders[driverId] = (driverOrders[driverId] ?? 0) + 1;
      }

      records.add(
        PaymentRecord(
          customerName: data['customerName'] as String,
          payment: Payment(
            id: document.id,
            orderId: document.id,
            amount: amount,
            method: method,
            status: status,
          ),
        ),
      );
    }

    final pendingCash = <DriverCash>[];
    for (final driverId in driverAmounts.keys) {
      final driver = await _firestore.collection('users').doc(driverId).get();
      pendingCash.add(
        DriverCash(
          driverId: driverId,
          driverName: driver.data()!['name'] as String,
          amount: driverAmounts[driverId]!,
          ordersCount: driverOrders[driverId]!,
        ),
      );
    }

    return PaymentsOverview(
      todayTotal: electronicTotal + receivedCash,
      electronicTotal: electronicTotal,
      cashWithDrivers: cashWithDrivers,
      pendingCash: pendingCash,
      recent: records.take(10).toList(),
    );
  }

  bool _isToday(Timestamp? time) {
    if (time == null) return true;
    final date = time.toDate();
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }
}
