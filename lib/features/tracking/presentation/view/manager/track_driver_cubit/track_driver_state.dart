import 'package:waslha/features/tracking/data/driver_location.dart';

abstract class TrackDriverState {
  const TrackDriverState();
}

class TrackDriverInitial extends TrackDriverState {
  const TrackDriverInitial();
}

class TrackDriverLoading extends TrackDriverState {
  const TrackDriverLoading();
}

class TrackDriverLoaded extends TrackDriverState {
  final DriverLocation driverLocation;

  const TrackDriverLoaded(this.driverLocation);
}

class TrackDriverError extends TrackDriverState {
  final String message;

  const TrackDriverError(this.message);
}