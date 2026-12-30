import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/core/widgets/gradient_background.dart';
import 'package:waslha/core/widgets/screen_header.dart';
import 'package:waslha/features/payment/data/payment_model.dart';
import 'package:waslha/features/payment/presentation/view/manager/pay_cubit/pay_cubit.dart';
import 'package:waslha/features/payment/presentation/view/manager/pay_cubit/pay_state.dart';
import 'package:waslha/features/payment/presentation/view/payment_failure_view.dart';
import 'package:waslha/features/payment/presentation/view/payment_success_view.dart';
import 'package:waslha/features/payment/presentation/view/widgets/payment_cards.dart';
import 'package:waslha/features/payment/repository/payment_repository.dart';

class PaymentView extends StatelessWidget {
  const PaymentView({
    super.key,
    required this.orderId,
    required this.amount,
    required this.orderPrice,
    required this.isUrgent,
    required this.address,
    required this.expectedDelivery,
  });

  final String orderId;
  final int amount;
  final int orderPrice;
  final bool isUrgent;
  final String address;
  final String expectedDelivery;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PayCubit(context.read<PaymentRepository>()),
      child: Scaffold(
        body: GradientBackground(
          child: SafeArea(
            child: BlocConsumer<PayCubit, PayState>(
              listener: (context, state) async {
                if (state is PaySuccess) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentSuccessView(
                        orderId: orderId,
                        amount: amount,
                        expectedDelivery: expectedDelivery,
                        isCash: state.method == PaymentMethod.cash,
                      ),
                    ),
                  );
                }
                if (state is PayFailure) {
                  final cubit = context.read<PayCubit>();
                  final method = await Navigator.push<PaymentMethod>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentFailureView(orderId: orderId),
                    ),
                  );
                  if (method == null) return;
                  cubit.selectMethod(method);
                  cubit.pay(orderId, amount);
                }
              },
              builder: (context, state) {
                final cubit = context.read<PayCubit>();
                final isElectronic = state.method == PaymentMethod.electronic;

                return Column(
                  children: [
                    const ScreenHeader(title: 'الدفع'),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          AmountCard(
                            orderId: orderId,
                            amount: amount,
                            orderPrice: orderPrice,
                            isUrgent: isUrgent,
                          ),
                          const SizedBox(height: 12),
                          AddressCard(
                            address: address,
                            onEdit: () => Navigator.maybePop(context),
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'طريقة الدفع',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          MethodCard(
                            icon: Icons.credit_card,
                            title: 'إلكتروني',
                            subtitle: 'ادفع الآن عبر Qistass Pay (تجريبي)',
                            isSelected: isElectronic,
                            onTap: () =>
                                cubit.selectMethod(PaymentMethod.electronic),
                          ),
                          MethodCard(
                            icon: Icons.payments_outlined,
                            title: 'عند الاستلام',
                            subtitle: 'ادفع نقداً للسائق',
                            isSelected: !isElectronic,
                            onTap: () =>
                                cubit.selectMethod(PaymentMethod.cash),
                          ),
                          Text(
                            isElectronic
                                ? 'رح تنتقل لصفحة الدفع الآمنة، وبترجع للتطبيق بعد ما تخلص.'
                                : 'السائق بيحصّل المبلغ وبيأكد الاستلام من التطبيق.',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.orange,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppColors.orange,
                          minimumSize: const Size(double.infinity, 54),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: state is PayLoading
                            ? null
                            : () => cubit.pay(orderId, amount),
                        child: state is PayLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Text(
                                isElectronic
                                    ? 'ادفع الآن · ${MoneyFormatter.format(amount)}'
                                    : 'تأكيد الطلب · الدفع عند الاستلام',
                              ),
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
}