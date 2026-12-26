import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';
import 'get_order_by_code_state.dart';

class GetOrderByCodeCubit extends Cubit<GetOrderByCodeState> {
  final OrderRepository _orderRepository;

  GetOrderByCodeCubit(this._orderRepository) : super(GetOrderByCodeInitial());

  Future<void> getOrderByCode(String rawCode) async {
    final raw = rawCode.trim();
    if (raw.isEmpty) {
      emit(GetOrderByCodeError('يرجى إدخال كود الفاتورة'));
      return;
    }

    final fullCode = raw.toUpperCase().startsWith('TKA-')
        ? raw.toUpperCase()
        : 'TKA-${raw.toUpperCase()}';

    emit(GetOrderByCodeLoading());
    try {
      final order = await _orderRepository.getOrderByCode(fullCode);
      if (order != null) {
        emit(GetOrderByCodeSuccess(order));
      } else {
        emit(
          GetOrderByCodeError(
            'الكود غير صحيح أو منتهي. تأكد منه أو تواصل مع البائع.',
          ),
        );
      }
    } catch (_) {
      emit(
        GetOrderByCodeError(
          'حدث خطأ أثناء البحث عن الفاتورة. حاول مرة ثانية.',
        ),
      );
    }
  }

  void reset() {
    if (state is GetOrderByCodeError) {
      emit(GetOrderByCodeInitial());
    }
  }
}