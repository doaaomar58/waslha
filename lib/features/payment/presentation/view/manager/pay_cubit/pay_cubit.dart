import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/payment/data/payment_model.dart';
import 'package:waslha/features/payment/presentation/view/manager/pay_cubit/pay_state.dart';
import 'package:waslha/features/payment/repository/payment_repository.dart';

class PayCubit extends Cubit<PayState> {
  final PaymentRepository _paymentRepository;

  PayCubit(this._paymentRepository)
      : super(const PayInitial(PaymentMethod.electronic));

  void selectMethod(PaymentMethod method) {
    if (state is PayLoading) return;
    emit(PayInitial(method));
  }

  Future<void> pay(String orderId, int amount) async {
    if (state is PayLoading) return;
    final method = state.method;

    if (method == PaymentMethod.cash) {
      emit(PaySuccess(method));
      return;
    }

    emit(PayLoading(method));
    try {
      await _paymentRepository.startElectronicPayment(orderId, amount);
      emit(PaySuccess(method));
    } catch (e) {
      emit(PayFailure(method));
    }
  }
}