import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/features/auth/data/app_user.dart';
import 'package:waslha/features/driver/presentation/view/driver_home_view.dart';
import 'package:waslha/features/orders/presentation/view/customer_home_view.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

void goToRoleHome(BuildContext context, UserRole role) {
  if (role == UserRole.admin) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('شاشة الأدمن لسا ما جهزت')),
    );
    return;
  }

  final Widget home = role == UserRole.driver
      ? DriverHomeView()
      : CustomerHomeView(
          orderRepository: context.read<OrderRepository>(),
        );

  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => home),
    (route) => false,
  );
}