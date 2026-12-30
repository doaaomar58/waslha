import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waslha/core/utils/whatsapp_launcher.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/presentation/view/manager/unpaid_order_cubit/unpaid_order_state.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class UnpaidOrderCubit extends Cubit<UnpaidOrderState> {
  UnpaidOrderCubit(this._orderRepository) : super(UnpaidOrderInitial());

  final OrderRepository _orderRepository;

  Future<void> sendCode(Order order) async {
    final opened = await WhatsappLauncher.open(
      phone: order.customerPhone,
      message:
          'أهلاً ${order.customerName}\n'
          'كود فاتورتك: ${order.code}\n'
          'أدخله بتطبيق وصّلها لتكمل طلبك.',
    );
    if (!opened) {
      emit(UnpaidOrderFailure('تعذر فتح واتساب'));
    }
  }

  Future<void> callCustomer(String phone) async {
    final opened = await launchUrl(Uri(scheme: 'tel', path: phone));
    if (!opened) {
      emit(UnpaidOrderFailure('تعذر فتح الاتصال'));
    }
  }

  Future<void> cancelOrder(String orderId) async {
    emit(UnpaidOrderLoading());
    try {
      await _orderRepository.updateStatus(orderId, OrderStatus.cancelled);
      emit(UnpaidOrderCancelled());
    } catch (error) {
      emit(UnpaidOrderFailure('تعذر إلغاء الطلب'));
    }
  }
}