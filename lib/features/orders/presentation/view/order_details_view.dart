import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/core/utils/whatsapp_launcher.dart';
import 'package:waslha/core/widgets/screen_header.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/presentation/view/manager/orders_board_cubit/orders_board_cubit.dart';

class OrderDetailsView extends StatelessWidget {
  final Order order;

  OrderDetailsView({super.key, required this.order});

  static String statusLabel(OrderStatus status) => switch (status) {
    OrderStatus.awaitingPayment => 'بانتظار الدفع',
    OrderStatus.preparing => 'قيد التجهيز',
    OrderStatus.delivering => 'قيد التوصيل',
    OrderStatus.delivered => 'تم التسليم',
    OrderStatus.cancelled => 'ملغي',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(16),
          children: [
            ScreenHeader(title: 'تفاصيل الطلب'),
            _summary(),
            Card(
              color: Colors.white,
              child: ListTile(
                title: Text(order.customerName),
                subtitle: Text(order.address ?? 'لم يحدد العنوان بعد'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => launchUrl(
                        Uri(scheme: 'tel', path: order.customerPhone),
                      ),
                      icon: Icon(Icons.call),
                    ),
                    IconButton(
                      onPressed: () => WhatsappLauncher.open(
                        phone: order.customerPhone,
                        message: 'بخصوص طلبك ${order.code}',
                      ),
                      icon: Icon(Icons.chat, color: AppColors.orange),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              color: Colors.white,
              child: ListTile(
                leading: Icon(Icons.payments_outlined),
                title: Text(MoneyFormatter.format(order.amount)),
              ),
            ),
            if (order.driverName != null)
              Card(
                color: Colors.white,
                child: ListTile(
                  leading: Icon(Icons.delivery_dining),
                  title: Text(order.driverName!),
                  subtitle: Text('السائق'),
                ),
              ),
            if (order.status != OrderStatus.delivered &&
                order.status != OrderStatus.cancelled)
              TextButton(
                onPressed: () {
                  context.read<OrdersBoardCubit>().cancelOrder(order.id);
                  Navigator.pop(context);
                },
                child: Text(
                  'إلغاء الطلب',
                  style: TextStyle(color: AppColors.red),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _summary() {
    final steps = ['الدفع', 'التجهيز', 'التوصيل', 'التسليم'];
    final reached = switch (order.status) {
      OrderStatus.awaitingPayment || OrderStatus.cancelled => -1,
      OrderStatus.preparing => 1,
      OrderStatus.delivering => 2,
      OrderStatus.delivered => 3,
    };
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Text(
            order.code,
            style: TextStyle(color: Colors.white, fontSize: 24),
          ),
          Text(
            statusLabel(order.status),
            style: TextStyle(color: AppColors.orange),
          ),
          SizedBox(height: 16),
          Row(
            children: [
              for (final (index, step) in steps.indexed)
                Expanded(
                  child: Column(
                    children: [
                      Icon(
                        index <= reached
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: index <= reached
                            ? AppColors.orange
                            : AppColors.muted,
                      ),
                      Text(step, style: TextStyle(color: Colors.white)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}