import 'package:waslha/features/tracking/data/driver_location.dart';

class AdminAlert {
  final String orderCode;
  final int receivedAmount;
  final String reason;

  AdminAlert({
    required this.orderCode,
    required this.receivedAmount,
    required this.reason,
  });
}

class DriverMockServer {
  static final List<DriverLocation> locations = [];
  static final List<AdminAlert> alerts = [];
}