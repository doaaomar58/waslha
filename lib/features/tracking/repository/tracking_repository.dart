import 'package:wasleh/features/tracking/data/driver_location.dart';

abstract class TrackingRepository {
  Stream<DriverLocation> watchDriverLocation(String driverId);
}
