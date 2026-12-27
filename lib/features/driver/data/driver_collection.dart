class CollectionItem {
  final String code;
  final String customerName;
  final int amount;
  final bool isCollected;

  CollectionItem({
    required this.code,
    required this.customerName,
    required this.amount,
    required this.isCollected,
  });
}

class DeliveryReceipt {
  final String code;
  final int amount;
  final String time;
  final String remainingText;

  DeliveryReceipt({
    required this.code,
    required this.amount,
    required this.time,
    required this.remainingText,
  });
}

class DriverCollection {
  final int cashInHand;
  final String summaryText;
  final int remaining;
  final bool canHandover;
  final List<String> reasons;
  final List<CollectionItem> items;
  final DeliveryReceipt? receipt;

  DriverCollection({
    required this.cashInHand,
    required this.summaryText,
    required this.remaining,
    required this.canHandover,
    required this.reasons,
    required this.items,
    this.receipt,
  });
}