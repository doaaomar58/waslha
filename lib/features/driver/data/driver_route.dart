enum StopState { done, current, pending }

class RouteStop {
  final String number;
  final String title;
  final String subtitle;
  final String badge;
  final String phone;
  final double latitude;
  final double longitude;
  final StopState state;

  RouteStop({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.phone,
    required this.latitude,
    required this.longitude,
    required this.state,
  });
}

class Parcel {
  final String orderId;
  final String code;
  final String subtitle;
  final bool isChecked;

  Parcel({
    required this.orderId,
    required this.code,
    required this.subtitle,
    required this.isChecked,
  });
}

class CurrentDelivery {
  final String orderId;
  final String title;
  final int amount;
  final bool isPaid;
  final String actionLabel;

  CurrentDelivery({
    required this.orderId,
    required this.title,
    required this.amount,
    required this.isPaid,
    required this.actionLabel,
  });
}

class DriverRoute {
  final CurrentDelivery? current;
  final String warehouseName;
  final List<RouteStop> stops;
  final List<Parcel> parcels;
  final String checkedText;
  final bool canConfirm;
  final bool isPickedUp;

  DriverRoute({
    required this.warehouseName,
    required this.stops,
    required this.parcels,
    required this.checkedText,
    required this.canConfirm,
    required this.isPickedUp,
    this.current,
  });
}