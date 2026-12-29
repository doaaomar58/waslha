import 'package:waslha/features/payment/data/payments_overview.dart';

sealed class AdminPayState {
  const AdminPayState();
}

final class AdminPayLoading extends AdminPayState {
  const AdminPayLoading();
}

final class AdminPaySuccess extends AdminPayState {
  final PaymentsOverview overview;
  const AdminPaySuccess(this.overview);
}

final class AdminPayFailure extends AdminPayState {
  final String message;
  const AdminPayFailure(this.message);
}