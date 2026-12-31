sealed class UnpaidOrderState {}

class UnpaidOrderInitial extends UnpaidOrderState {}

class UnpaidOrderLoading extends UnpaidOrderState {}

class UnpaidOrderCancelled extends UnpaidOrderState {}

class UnpaidOrderFailure extends UnpaidOrderState {
  UnpaidOrderFailure(this.message);

  final String message;
}