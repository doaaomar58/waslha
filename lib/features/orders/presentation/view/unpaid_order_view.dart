import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/core/widgets/gradient_background.dart';
import 'package:waslha/core/widgets/screen_header.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/presentation/view/manager/unpaid_order_cubit/unpaid_order_cubit.dart';
import 'package:waslha/features/orders/presentation/view/manager/unpaid_order_cubit/unpaid_order_state.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';
import 'package:waslha/features/payment/presentation/view/widgets/payment_cards.dart';

class UnpaidOrderView extends StatelessWidget {
  const UnpaidOrderView({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => UnpaidOrderCubit(context.read<OrderRepository>()),
      child: Scaffold(
        body: GradientBackground(
          child: SafeArea(
            child: BlocConsumer<UnpaidOrderCubit, UnpaidOrderState>(
              listener: (context, state) {
                if (state is UnpaidOrderFailure) {
                  showMessage(context, state.message);
                }
                if (state is UnpaidOrderCancelled) {
                  showMessage(context, 'تم إلغاء الطلب');
                  Navigator.pop(context);
                }
              },
              builder: (context, state) {
                final cubit = context.read<UnpaidOrderCubit>();

                return Column(
                  children: [
                    const ScreenHeader(title: 'تفاصيل الطلب'),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          buildOrderCard(),
                          const SizedBox(height: 12),
                          buildCustomerCard(cubit),
                          const SizedBox(height: 12),
                          buildPaymentCard(),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1FA971),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: () => cubit.sendCode(order),
                              icon: const Icon(Icons.chat_bubble_outline),
                              label: const Text('إعادة إرسال الكود عبر واتساب'),
                            ),
                          ),
                          const SizedBox(height: 8),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppColors.ink,
                              ),
                              onPressed: () => showMessage(
                                context,
                                'التحقق من الدفع رح يتوفر قريباً',
                              ),
                              icon: const Icon(Icons.refresh),
                              label: const Text('تحقق من الدفع'),
                            ),
                          ),
                          TextButton(
                            onPressed: state is UnpaidOrderLoading
                                ? null
                                : () => confirmCancel(context, cubit),
                            child: const Text(
                              'إلغاء الطلب',
                              style: TextStyle(color: Colors.red),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  void showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  void confirmCancel(BuildContext context, UnpaidOrderCubit cubit) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('إلغاء الطلب ${order.code}؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('رجوع'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                cubit.cancelOrder(order.id);
              },
              child: const Text('تأكيد الإلغاء'),
            ),
          ],
        );
      },
    );
  }

  Widget buildOrderCard() {
    const muted = TextStyle(color: Colors.white70, fontSize: 12);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('رقم الطلب', style: muted),
                  Text(
                    order.code,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              buildBadge('بانتظار الدفع'),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              buildStep('الدفع', true),
              buildLine(),
              buildStep('التجهيز', false),
              buildLine(),
              buildStep('التوصيل', false),
              buildLine(),
              buildStep('التسليم', false),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('المبلغ', style: muted),
                  Text(
                    MoneyFormatter.format(order.amount),
                    style: const TextStyle(
                      color: AppColors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.orange,
                size: 48,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildStep(String title, bool isCurrent) {
    final color = isCurrent ? AppColors.orange : Colors.white38;

    return Column(
      children: [
        Icon(
          isCurrent ? Icons.radio_button_checked : Icons.circle_outlined,
          color: color,
        ),
        Text(title, style: TextStyle(color: color, fontSize: 11)),
      ],
    );
  }

  Widget buildLine() {
    return const Expanded(child: Divider(color: Colors.white24));
  }

  Widget buildBadge(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3C4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        title,
        style: const TextStyle(color: Color(0xFF8A6D00), fontSize: 12),
      ),
    );
  }

  Widget buildCustomerCard(UnpaidOrderCubit cubit) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: whiteCardDecoration(Colors.white),
      child: Row(
        children: [
          const IconBox(icon: Icons.person_outline, isActive: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customerName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  order.address ?? 'لسا ما حدد موقعه',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => cubit.callCustomer(order.customerPhone),
            icon: const Icon(Icons.phone_outlined),
          ),
          IconButton(
            onPressed: () => cubit.sendCode(order),
            icon: const Icon(Icons.chat_bubble, color: AppColors.orange),
          ),
        ],
      ),
    );
  }

  Widget buildPaymentCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: whiteCardDecoration(Colors.white),
      child: Row(
        children: [
          const IconBox(icon: Icons.credit_card, isActive: true),
          const SizedBox(width: 12),
          const Expanded(child: Text('الدفع ما تأكد بعد')),
          buildBadge('معلّق'),
        ],
      ),
    );
  }
}
