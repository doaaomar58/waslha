import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/warehouses/presentation/view/add_warehouse_view.dart';
import 'package:waslha/features/warehouses/presentation/view/manager/warehouses_cubit/warehouses_cubit.dart';
import 'package:waslha/features/warehouses/presentation/view/manager/warehouses_cubit/warehouses_state.dart';

class WarehousesView extends StatelessWidget {
  WarehousesView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WarehousesCubit>();
    return Scaffold(
      appBar: AppBar(title: Text('المستودعات')),
      body: BlocBuilder<WarehousesCubit, WarehousesState>(
        buildWhen: (_, state) => state is! WarehousesFailure,
        builder: (context, state) {
          if (state is! WarehousesSuccess) {
            return Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: EdgeInsets.all(16),
            children: [
              for (final item in state.items)
                Card(
                  color: Colors.white,
                  child: ListTile(
                    leading: Icon(
                      Icons.location_on,
                      size: 36,
                      color: AppColors.orange,
                    ),
                    title: Text(item.warehouse.name),
                    subtitle: Text(
                      '${item.warehouse.address}\n'
                          '${item.ordersCount} طلبات · ${item.driversCount} سائقين',
                    ),
                  ),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.ink),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: cubit,
                  child: AddWarehouseView(),
                ),
              ),
            ),
            icon: Icon(Icons.add),
            label: Text('إضافة مستودع'),
          ),
        ),
      ),
    );
  }
}