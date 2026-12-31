import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/features/admin/presentation/view/admin_roles_view.dart';
import 'package:waslha/features/auth/data/app_user.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';
import 'package:waslha/features/driver/presentation/view/driver_home_view.dart';
import 'package:waslha/features/orders/data/order_model.dart';
import 'package:waslha/features/orders/presentation/view/customer_home_view.dart';
import 'package:waslha/features/orders/presentation/view/enter_invoice_code_view.dart';
import 'package:waslha/features/orders/presentation/view/my_orders_view.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';
import 'package:waslha/features/tracking/presentation/view/track_driver_view.dart';

void goToRoleHome(BuildContext context, UserRole role) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (homeContext) => _homeFor(homeContext, role)),
    (route) => false,
  );
}

Widget _homeFor(BuildContext context, UserRole role) {
  if (role == UserRole.admin) {
    return const AdminRolesView();
  }
  if (role == UserRole.driver) {
        return DriverHomeView(
      driverId: context.read<AuthRepository>().currentUserId,
    );
  }
    return CustomerHomeView(
    orderRepository: context.read<OrderRepository>(),
    customerName: context.read<AuthRepository>().currentUserName,
    onEnterInvoiceCodeTap: () => openInvoiceCode(context),
    onViewAllOrdersTap: () => openMyOrders(context),
    onTrackOrderTap: () => openTracking(context),
    onBottomNavTap: (index) {
          if (index == 2) {
        openTracking(context);
      }
      if (index == 3) {
        showSoon(context);
      }
    },
  );
}

void openInvoiceCode(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => const EnterInvoiceCodeView()),
  );
}

void openMyOrders(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => MyOrdersView(
        orderRepository: context.read<OrderRepository>(),
        onAddInvoiceTap: () => openInvoiceCode(context),
      ),
    ),
  );
}

void showSoon(BuildContext context) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('هالقسم رح يتوفر قريباً')));
}

Future<void> openTracking(BuildContext context) async {
  final orders = await context.read<OrderRepository>().watchOrders().first;
  if (!context.mounted) {
    return;
  }

  for (final order in orders) {
    if (order.status == OrderStatus.delivering &&
        order.driverId != null &&
        order.latitude != null &&
        order.longitude != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TrackDriverView(
            driverId: order.driverId!,
            driverName: order.driverName ?? 'السائق',
            driverPhone: order.driverPhone ?? '',
            orderCode: order.code,
            customerLatitude: order.latitude!,
            customerLongitude: order.longitude!,
          ),
        ),
      );
      return;
    }
  }

    final isWaitingDriver = orders.any(
    (order) => order.status == OrderStatus.preparing,
  );
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        isWaitingDriver
            ? 'طلبك بانتظار السائق، وبتقدر تتبعه أول ما يطلع بالطريق 🛵'
            : 'ما في طلب بالطريق حالياً',
      ),
    ),
  );
}