enum DriverStatus { unavailable, locationOff, searching, offer, offerMissed, busy }

class OrderOffer {
  final String code;
  final int amount;
  final bool isUrgent;
  final String from;
  final String to;
  final String details;
  final String timeLeft;
  final double progress;

  OrderOffer({
    required this.code,
    required this.amount,
    required this.isUrgent,
    required this.from,
    required this.to,
    required this.details,
    required this.timeLeft,
    required this.progress,
  });
}

class RouteSummary {
  final String title;
  final String doneText;
  final double progress;
  final int cashTotal;

  RouteSummary({
    required this.title,
    required this.doneText,
    required this.progress,
    required this.cashTotal,
  });
}

class DriverHome {
  final String driverName;
  final DriverStatus status;
  final bool isAvailable;
  final OrderOffer? offer;
  final RouteSummary? summary;

  DriverHome({
    required this.driverName,
    required this.status,
    required this.isAvailable,
    this.offer,
    this.summary,
  });
}