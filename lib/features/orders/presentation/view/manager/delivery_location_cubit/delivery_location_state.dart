sealed class DeliveryLocationState {}

final class DeliveryLocationInitial extends DeliveryLocationState {}

final class DeliveryLocationFound extends DeliveryLocationState {
  final double latitude;
  final double longitude;
  DeliveryLocationFound(this.latitude, this.longitude);
}

final class DeliveryLocationSaving extends DeliveryLocationState {}

final class DeliveryLocationSaved extends DeliveryLocationState {}

final class DeliveryLocationFailure extends DeliveryLocationState {
  final String message;
  DeliveryLocationFailure(this.message);
}