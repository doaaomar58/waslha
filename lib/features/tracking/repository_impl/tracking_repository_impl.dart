import 'package:wasleh/features/tracking/data/driver_location.dart';
import 'package:wasleh/features/tracking/repository/tracking_repository.dart';

class TrackingRepositoryImpl implements TrackingRepository {
  @override
  Stream<DriverLocation> watchDriverLocation(String driverId) {
    return Stream.periodic(const Duration(seconds: 2), (step) {
      return DriverLocation(
        driverId: driverId,
        latitude: 33.5045 + step * 0.0003,
        longitude: 36.2466 + step * 0.0003,
        updatedAt: DateTime.now(),
      );
    }).take(50);
  }
}
