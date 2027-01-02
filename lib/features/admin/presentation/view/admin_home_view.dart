import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/features/admin/presentation/view/admin_account_view.dart';
import 'package:waslha/features/admin/presentation/view/dispatch_view.dart';
import 'package:waslha/features/admin/presentation/view/management_view.dart';
import 'package:waslha/features/orders/presentation/view/admin_orders_view.dart';
import 'package:waslha/features/warehouses/presentation/view/manager/warehouses_cubit/warehouses_cubit.dart';
import 'package:waslha/features/warehouses/repository/warehouse_repository.dart';

class AdminHomeView extends StatefulWidget {
  AdminHomeView({super.key});

  @override
  State<AdminHomeView> createState() => _AdminHomeViewState();
}

class _AdminHomeViewState extends State<AdminHomeView> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          WarehousesCubit(context.read<WarehouseRepository>()),
      child: Scaffold(
        body: [
          AdminOrdersView(),
          DispatchView(),
          ManagementView(),
          AdminAccountView(),
        ][_index],        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (index) {
            if (index < 2) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text('قريباً')));
              return;
            }
            setState(() => _index = index);
          },
          destinations: [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'الطلبات',
            ),
            NavigationDestination(
              icon: Icon(Icons.location_on_outlined),
              label: 'التوزيع',
            ),
            NavigationDestination(icon: Icon(Icons.list), label: 'الإدارة'),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }
}