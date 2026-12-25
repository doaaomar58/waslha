class DriverLocation {
  final String driverId;
  final double latitude;
  final double longitude;
  final DateTime updatedAt;

  const DriverLocation({
    required this.driverId,
    required this.latitude,
    required this.longitude,
    required this.updatedAt,
  });
}
