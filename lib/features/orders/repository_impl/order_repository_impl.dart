import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:geolocator/geolocator.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class OrderRepositoryImpl implements OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection('orders');

  @override
  Stream<List<Order>> watchOrders() async* {
    final userId = _auth.currentUser!.uid;
    final role = await _loadRole(userId);
    Query<Map<String, dynamic>> query = _orders;

    if (role == 'customer') {
      query = _orders.where('customerId', isEqualTo: userId);
    } else if (role == 'driver') {
      query = _orders.where('driverId', isEqualTo: userId);
    }

    yield* query.snapshots().map((snapshot) {
      return [
        for (final document in snapshot.docs)
          _toOrder(document.id, document.data()),
      ];
    });
  }

  @override
  Stream<List<Order>> watchAvailableOrders() {
    return _orders
        .where('driverId', isNull: true)
        .where('status', isEqualTo: OrderStatus.preparing.name)
        .snapshots()
        .map((snapshot) {
          return [
            for (final document in snapshot.docs)
              _toOrder(document.id, document.data()),
          ];
        });
  }

  @override
  Future<void> claimOrder(String id) async {
    await _firestore.runTransaction((transaction) async {
      final document = await transaction.get(_orders.doc(id));
      if (document.data()!['driverId'] != null) {
        throw Exception('أخذ سائق آخر هذا الطلب');
      }
      transaction.update(_orders.doc(id), {
        'driverId': _auth.currentUser!.uid,
      });
    });
  }

  @override
  Future<Order?> getOrderByCode(String code) async {
    final document = await _orders.doc(code).get();
    final data = document.data();
    if (data == null) {
      return null;
    }

    final userId = _auth.currentUser!.uid;
    if (data['customerId'] == null && await _loadRole(userId) == 'customer') {
      await _orders.doc(code).update({'customerId': userId});
      data['customerId'] = userId;
    }

    return _toOrder(code, data);
  }

  @override
  Future<void> addOrder(Order order) async {
    await _orders.doc(order.code).set({
      'customerName': order.customerName,
      'customerPhone': order.customerPhone,
      'amount': order.amount,
      'deliveryType': order.deliveryType.name,
      'status': order.status.name,
      'createdAt': Timestamp.fromDate(order.createdAt),
      'customerId': order.customerId,
      'driverId': order.driverId,
      'address': order.address,
      'latitude': order.latitude,
      'longitude': order.longitude,
    });
  }

  @override
  Future<void> updateStatus(String id, OrderStatus status) async {
    await _orders.doc(id).update({'status': status.name});
  }

  @override
  Future<void> saveDelivery({
    required String orderId,
    required DeliveryType deliveryType,
    required String address,
    required String note,
    required double latitude,
    required double longitude,
  }) async {
    if (address.trim().isEmpty) {
      throw Exception('Address is required');
    }
    final fullAddress = note.trim().isEmpty ? address : '$address - $note';
    await _orders.doc(orderId).update({
      'deliveryType': deliveryType.name,
      'address': fullAddress,
      'latitude': latitude,
      'longitude': longitude,
    });
  }

  @override
  Future<(double, double)> getCurrentLocation() async {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }
    final position = await Geolocator.getCurrentPosition();
    return (position.latitude, position.longitude);
  }

  Future<String> _loadRole(String userId) async {
    final document = await _firestore.collection('users').doc(userId).get();
    return document.data()!['role'] as String;
  }

  Order _toOrder(String code, Map<String, dynamic> data) {
    return Order(
      id: code,
      code: code,
      customerName: data['customerName'] as String,
      customerPhone: data['customerPhone'] as String,
      amount: (data['amount'] as num).toInt(),
      deliveryType: DeliveryType.values.byName(data['deliveryType'] as String),
      status: OrderStatus.values.byName(data['status'] as String),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      customerId: data['customerId'] as String?,
      driverId: data['driverId'] as String?,
      address: data['address'] as String?,
      latitude: (data['latitude'] as num?)?.toDouble(),
      longitude: (data['longitude'] as num?)?.toDouble(),
      driverName: data['driverName'] as String?,
      driverPhone: data['driverPhone'] as String?,
    );
  }
}