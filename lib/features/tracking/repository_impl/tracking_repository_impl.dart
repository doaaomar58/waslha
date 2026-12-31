import 'package:cloud_firestore/cloud_firestore.dart' hide Order;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/tracking/data/driver_location.dart';
import 'package:waslha/features/tracking/repository/tracking_repository.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<DriverLocation> watchDriverLocation(String driverId) {
    return _firestore
        .collection('orders')
        .where('customerId', isEqualTo: FirebaseAuth.instance.currentUser!.uid)
        .where('driverId', isEqualTo: driverId)
        .where('status', isEqualTo: OrderStatus.delivering.name)
        .snapshots()
        .where(
          (snapshot) =>
              snapshot.docs.isNotEmpty &&
              snapshot.docs.first.data()['driverLatitude'] != null,
        )
        .map((snapshot) {
          final data = snapshot.docs.first.data();
          final time = data['locationUpdatedAt'] as Timestamp?;
          return DriverLocation(
            driverId: driverId,
            latitude: (data['driverLatitude'] as num).toDouble(),
            longitude: (data['driverLongitude'] as num).toDouble(),
            updatedAt: time?.toDate() ?? DateTime.now(),
          );
        });
  }
}