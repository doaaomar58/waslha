import 'package:waslha/features/payment/data/payment_model.dart';

sealed class PayState {
  final PaymentMethod method;
  const PayState(this.method);
}

final class PayInitial extends PayState {
  const PayInitial(super.method);
}

final class PayLoading extends PayState {
  const PayLoading(super.method);
}

final class PaySuccess extends PayState {
  const PaySuccess(super.method);
}

final class PayFailure extends PayState {
  const PayFailure(super.method);
}