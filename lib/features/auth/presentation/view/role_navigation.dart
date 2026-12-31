import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/features/admin/presentation/view/admin_roles_view.dart';
import 'package:waslha/features/auth/data/app_user.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';
import 'package:waslha/features/driver/presentation/view/driver_home_view.dart';
import 'package:waslha/features/orders/presentation/view/customer_home_view.dart';
import 'package:waslha/features/orders/presentation/view/enter_invoice_code_view.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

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
    onEnterInvoiceCodeTap: () => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const EnterInvoiceCodeView()),
    ),
  );
}