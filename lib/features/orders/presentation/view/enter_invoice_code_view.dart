import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/orders/presentation/view/manager/get_orders_cubit/get_order_by_code_cubit.dart';
import 'package:waslha/features/orders/presentation/view/manager/get_orders_cubit/get_order_by_code_state.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

import 'invoice_details_view.dart';

class EnterInvoiceCodeView extends StatefulWidget {
  const EnterInvoiceCodeView({super.key});

  @override
  State<EnterInvoiceCodeView> createState() => _EnterInvoiceCodeViewState();
}

class _EnterInvoiceCodeViewState extends State<EnterInvoiceCodeView> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetOrderByCodeCubit(context.read<OrderRepository>()),
      child: BlocConsumer<GetOrderByCodeCubit, GetOrderByCodeState>(
        listener: (context, state) {
          if (state is GetOrderByCodeSuccess) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => InvoiceDetailsView(order: state.order),
              ),
            );
          }
        },
        builder: (context, state) {
          final isLoading = state is GetOrderByCodeLoading;
          final hasError = state is GetOrderByCodeError;
          final errorMessage = state is GetOrderByCodeError
              ? state.message
              : '';

          return Scaffold(
            backgroundColor: AppColors.background,
            body: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [
                    AppColors.orangeSoft.withValues(alpha: 0.6),
                    AppColors.background,
                  ],
                ),
              ),
              child: SafeArea(
                child: CustomScrollView(
                  slivers: [
                    SliverFillRemaining(
                      hasScrollBody: false,

                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.of(context).maybePop(),
                                child: Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: AppColors.line),
                                  ),
                                  child: const Icon(
                                    Icons.chevron_left_rounded,
                                    color: AppColors.ink,
                                    size: 24,
                                  ),
                                ),
                              ),
                              const Expanded(
                                child: Text(
                                  'كود الفاتورة',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.ink,
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 42),
                            ],
                          ),
                          const SizedBox(height: 36),
                          Center(
                            child: Container(
                              width: 84,
                              height: 84,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color:
                                        (hasError
                                                ? AppColors.red
                                                : AppColors.orange)
                                            .withValues(alpha: 0.12),
                                    blurRadius: 24,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Icon(
                                hasError
                                    ? Icons.error_outline_rounded
                                    : Icons.inventory_2_rounded,
                                size: 40,
                                color: hasError
                                    ? AppColors.red
                                    : AppColors.orange,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            hasError ? 'تأكد من الكود' : 'أدخل كود فاتورتك',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: AppColors.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            hasError
                                ? 'الكود المكتوب ما لقيناه ممكن في حرف غلط.'
                                : 'الكود وصلك على واتساب من البائع، وبعدو بتشوف تفاصيل طلبك.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.muted,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: Container(
                              height: 58,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: hasError
                                      ? AppColors.red
                                      : AppColors.line,
                                  width: hasError ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: const BoxDecoration(
                                      border: Border(
                                        right: BorderSide(
                                          color: AppColors.line,
                                        ),
                                      ),
                                    ),
                                    child: const Text(
                                      'TKA-',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: TextField(
                                      controller: _controller,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 3,
                                        color: AppColors.ink,
                                      ),
                                      decoration: const InputDecoration(
                                        hintText: '4821',
                                        hintStyle: TextStyle(
                                          color: AppColors.line,
                                          letterSpacing: 3,
                                        ),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 12,
                                        ),
                                      ),
                                      onChanged: (_) => context
                                          .read<GetOrderByCodeCubit>()
                                          .reset(),
                                      onSubmitted: (_) => context
                                          .read<GetOrderByCodeCubit>()
                                          .getOrderByCode(_controller.text),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (hasError)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.redSoft,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.warning_amber_rounded,
                                    color: AppColors.red,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      errorMessage,
                                      style: const TextStyle(
                                        color: AppColors.red,
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            const Text(
                              'اكتب الكود زي ما وصلك على واتساب',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.muted,
                              ),
                            ),
                          const Spacer(),
                          SizedBox(
                            height: 54,
                            child: ElevatedButton(
                              onPressed: isLoading
                                  ? null
                                  : () => context
                                        .read<GetOrderByCodeCubit>()
                                        .getOrderByCode(_controller.text),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.ink,
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: const StadiumBorder(),
                              ),
                              child: isLoading
                                  ? const SizedBox(
                                      height: 22,
                                      width: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'متابعة',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextButton(
                            onPressed: () {},
                            child: const Text.rich(
                              TextSpan(
                                text: 'ما وصلك كود؟ ',
                                style: TextStyle(
                                  color: AppColors.muted,
                                  fontSize: 13,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'تواصل مع البائع',
                                    style: TextStyle(
                                      color: AppColors.orange,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
