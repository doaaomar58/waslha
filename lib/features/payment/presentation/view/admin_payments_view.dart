import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/core/widgets/gradient_background.dart';
import 'package:waslha/core/widgets/screen_header.dart';
import 'package:waslha/features/payment/data/payment_model.dart';
import 'package:waslha/features/payment/data/payments_overview.dart';
import 'package:waslha/features/payment/presentation/view/manager/pay_cubit/admin_pay_cubit.dart';
import 'package:waslha/features/payment/presentation/view/manager/pay_cubit/admin_pay_state.dart';
import 'package:waslha/features/payment/presentation/view/widgets/payment_cards.dart';
import 'package:waslha/features/payment/repository/payment_repository.dart';

class AdminPaymentsView extends StatelessWidget {
  const AdminPaymentsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdminPayCubit(context.read<PaymentRepository>()),
      child: Scaffold(
        body: GradientBackground(
          child: SafeArea(
            child: Column(
              children: [
                const ScreenHeader(title: 'المدفوعات'),
                Expanded(
                  child: BlocConsumer<AdminPayCubit, AdminPayState>(
                    listener: (context, state) {
                      if (state is AdminPayFailure) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(state.message)),
                        );
                      }
                    },
                    buildWhen: (previous, current) =>
                        current is! AdminPayFailure,
                    builder: (context, state) {
                      if (state is! AdminPaySuccess) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      return buildContent(context, state.overview);
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildContent(BuildContext context, PaymentsOverview overview) {
    const title = TextStyle(fontSize: 17, fontWeight: FontWeight.bold);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        buildTotalCard(overview),
        const SizedBox(height: 20),
        const Text('بانتظار تأكيدك', style: title),
        const SizedBox(height: 12),
        if (overview.pendingCash.isEmpty)
          const Text(
            'ما في مبالغ بانتظارك',
            style: TextStyle(color: AppColors.muted),
          ),
        for (final cash in overview.pendingCash)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: whiteCardDecoration(Colors.white),
            child: Column(
              children: [
                Row(
                  children: [
                    const IconBox(icon: Icons.person_outline, isActive: true),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            cash.driverName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'عدد الطلبات: ${cash.ordersCount}',
                            style: const TextStyle(
                              color: AppColors.muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      MoneyFormatter.format(cash.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () => context
                        .read<AdminPayCubit>()
                        .confirmCash(cash.driverId),
                    icon: const Icon(Icons.check),
                    label: const Text('تأكيد استلام النقد'),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        const Text('آخر العمليات', style: title),
        const SizedBox(height: 12),
        for (final record in overview.recent)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: whiteCardDecoration(Colors.white),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        record.payment.orderId,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        record.customerName,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      MoneyFormatter.format(record.payment.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    buildStatusBadge(record.payment.status),
                  ],
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget buildTotalCard(PaymentsOverview overview) {
    const light = TextStyle(color: Colors.white70, fontSize: 12);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('مدفوعات اليوم (تجريبي)', style: light),
          const SizedBox(height: 8),
          Text(
            MoneyFormatter.format(overview.todayTotal),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: AppColors.darkSurface, height: 32),
          Text(
            'إلكتروني ${MoneyFormatter.format(overview.electronicTotal)}',
            style: light,
          ),
          Text(
            'نقدي لدى السائقين ${MoneyFormatter.format(overview.cashWithDrivers)}',
            style: light,
          ),
        ],
      ),
    );
  }

  Widget buildStatusBadge(PaymentStatus status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.orangeSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(statusLabel(status), style: const TextStyle(fontSize: 11)),
    );
  }

  String statusLabel(PaymentStatus status) {
    return switch (status) {
      PaymentStatus.paid => 'مدفوع',
      PaymentStatus.pending => 'معلّق',
      PaymentStatus.refunded => 'مُسترجع',
      PaymentStatus.failed => 'فشل',
      PaymentStatus.collected => 'مع السائق',
      PaymentStatus.received => 'تم الاستلام',
    };
  }
}