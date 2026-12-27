import 'package:waslha/features/driver/data/driver_home.dart';

sealed class AvailabilityState {}

final class AvailabilityLoading extends AvailabilityState {}

final class AvailabilitySuccess extends AvailabilityState {
  final DriverHome home;
  AvailabilitySuccess(this.home);
}

final class AvailabilityFailure extends AvailabilityState {
  final String message;
  AvailabilityFailure(this.message);
}