import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/core/widgets/gradient_background.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/data/orders_board.dart';
import 'package:waslha/features/orders/presentation/view/manager/orders_board_cubit/orders_board_cubit.dart';
import 'package:waslha/features/orders/presentation/view/manager/orders_board_cubit/orders_board_state.dart';
import 'package:waslha/features/orders/presentation/view/order_details_view.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

import '../../../admin/presentation/view/dispatch_view.dart';
import 'alerts_view.dart';
import 'new_order_view.dart';

class AdminOrdersView extends StatelessWidget {
  AdminOrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
      OrdersBoardCubit(context.read<OrderRepository>())
        ..watch(OrdersFilter.all),
      child: Scaffold(
        bottomNavigationBar: Builder(
          builder: (context) {
            Widget button(IconData icon, String label, Widget page) {
              return TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => page),
                ),
                icon: Icon(icon),
                label: Text(label),
              );
            }

            return SafeArea(
              child: Wrap(
                alignment: WrapAlignment.spaceEvenly,
                children: [
                  button(Icons.add, 'طلب جديد', NewOrderView()),
                  button(Icons.route, 'التوزيع', DispatchView()),
                  button(Icons.warning_amber, 'تحتاج تدخل',
                      AlertsView(isAttention: true)),
                  button(Icons.notifications_outlined, 'الإشعارات',
                      AlertsView(isAttention: false)),
                ],
              ),
            );
          },
        ),
        body: GradientBackground(
          child: SafeArea(
            child: BlocBuilder<OrdersBoardCubit, OrdersBoardState>(
              builder: (context, state) => switch (state) {
                OrdersBoardLoading() =>
                    Center(child: CircularProgressIndicator()),
                OrdersBoardFailure() => Center(child: Text(state.message)),
                OrdersBoardSuccess() => _content(context, state.board),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, OrdersBoard board) {
    final cubit = context.read<OrdersBoardCubit>();
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        Text('لوحة التحكم', style: TextStyle(color: AppColors.muted)),
        Text(
          'الطلبات',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
        ),
        Row(
          children: [
            _stat('بانتظار الدفع', board.awaitingPaymentCount),
            _stat('قيد التنفيذ', board.inProgressCount),
            _stat('بانتظار التوزيع', board.waitingDriverCount),
          ],
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final (filter, label) in [
              (OrdersFilter.all, 'الكل'),
              (OrdersFilter.waitingDriver, 'بانتظار التوزيع'),
              (OrdersFilter.onTheWay, 'بالطريق'),
            ])
              ChoiceChip(
                label: Text(label),
                selected: board.filter == filter,
                onSelected: (_) => cubit.watch(filter),
              ),
          ],
        ),
        if (board.orders.isEmpty)
          Padding(
            padding: EdgeInsets.only(top: 64),
            child: Column(
              children: [
                Text('📦', style: TextStyle(fontSize: 72)),
                Text('ما في طلبات'),
              ],
            ),
          ),
        for (final order in board.orders) _order(context, cubit, order),
      ],
    );
  }

  Widget _stat(String label, int value) {
    return Expanded(
      child: Card(
        color: Colors.white,
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Column(
            children: [
              Text(label, style: TextStyle(fontSize: 11)),
              Text(
                '$value',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _order(BuildContext context, OrdersBoardCubit cubit, Order order) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(Icons.inventory_2_outlined, color: AppColors.orange),
        title: Text(order.code),
        subtitle: Text(
          '${order.customerName} · ${MoneyFormatter.format(order.amount)}',
        ),
        trailing: Text(OrderDetailsView.statusLabel(order.status)),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: cubit,
              child: OrderDetailsView(order: order),
            ),
          ),
        ),
      ),
    );
  }
}