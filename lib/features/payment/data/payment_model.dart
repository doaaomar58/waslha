enum PaymentMethod {
  electronic,
  cash,
}

enum PaymentStatus {
  pending,
  paid,
  refunded,
  failed,
  collected,
  received,
}

class Payment {
  final String id;
  final String orderId;
  final int amount;
  final PaymentMethod method;
  final PaymentStatus status;

  const Payment({
    required this.id,
    required this.orderId,
    required this.amount,
    required this.method,
    required this.status,
  });
}
