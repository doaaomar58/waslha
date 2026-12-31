import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/features/payment/data/payment_model.dart';
import 'package:waslha/features/payment/data/payments_overview.dart';
import 'package:waslha/features/payment/presentation/view/manager/pay_cubit/admin_pay_cubit.dart';
import 'package:waslha/features/payment/presentation/view/manager/pay_cubit/admin_pay_state.dart';
import 'package:waslha/features/payment/repository/payment_repository.dart';

class AdminPaymentsView extends StatelessWidget {
  const AdminPaymentsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdminPayCubit(context.read<PaymentRepository>()),
      child: Scaffold(
        appBar: AppBar(title: const Text('المدفوعات')),
        body: BlocConsumer<AdminPayCubit, AdminPayState>(
          listener: (context, state) {
            if (state is AdminPayFailure) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          buildWhen: (previous, current) => current is! AdminPayFailure,
          builder: (context, state) {
            if (state is! AdminPaySuccess) {
              return const Center(child: CircularProgressIndicator());
            }
            return _content(context, state.overview);
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, PaymentsOverview overview) {
    const title = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
    const light = TextStyle(color: Colors.white70);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('مدفوعات اليوم (تجريبي)', style: light),
              Text(
                MoneyFormatter.format(overview.todayTotal),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(color: AppColors.darkSurface),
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
        ),
        const SizedBox(height: 16),
        const Text('بانتظار تأكيدك', style: title),
        if (overview.pendingCash.isEmpty) const Text('ما في مبالغ بانتظارك'),
        for (final cash in overview.pendingCash)
          Card(
            color: Colors.white,
            child: Column(
              children: [
                ListTile(
                  title: Text(cash.driverName),
                  subtitle: Text('عدد الطلبات: ${cash.ordersCount}'),
                  trailing: Text(MoneyFormatter.format(cash.amount)),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.green,
                    ),
                    onPressed: () => context
                        .read<AdminPayCubit>()
                        .confirmCash(cash.driverId),
                    child: const Text('تأكيد استلام النقد'),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        const Text('آخر العمليات', style: title),
        for (final record in overview.recent)
          Card(
            color: Colors.white,
            child: ListTile(
              title: Text(record.payment.orderId),
              subtitle: Text(
                '${record.customerName} · ${_statusLabel(record.payment.status)}',
              ),
              trailing: Text(MoneyFormatter.format(record.payment.amount)),
            ),
          ),
      ],
    );
  }

  String _statusLabel(PaymentStatus status) {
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