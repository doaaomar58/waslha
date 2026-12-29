import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/payment/data/payments_overview.dart';
import 'package:waslha/features/payment/presentation/view/manager/pay_cubit/admin_pay_state.dart';
import 'package:waslha/features/payment/repository/payment_repository.dart';

class AdminPayCubit extends Cubit<AdminPayState> {
  final PaymentRepository _paymentRepository;
  late final StreamSubscription<PaymentsOverview> _subscription;

  AdminPayCubit(this._paymentRepository) : super(const AdminPayLoading()) {
    _subscription = _paymentRepository.watchOverview().listen(
      (overview) => emit(AdminPaySuccess(overview)),
      onError: (error) => emit(const AdminPayFailure('تعذر تحميل المدفوعات')),
    );
  }

  Future<void> confirmCash(String driverId) async {
    try {
      await _paymentRepository.confirmCashReceived(driverId);
    } catch (e) {
      emit(const AdminPayFailure('تعذر تأكيد الاستلام'));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
