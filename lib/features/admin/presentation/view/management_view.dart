import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/warehouses/presentation/view/manager/warehouses_cubit/warehouses_cubit.dart';
import 'package:waslha/features/warehouses/presentation/view/warehouses_view.dart';

class ManagementView extends StatelessWidget {
  ManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WarehousesCubit>();
    void soon() => ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text('قريباً')));
    return Scaffold(
      appBar: AppBar(title: Text('الإدارة')),
      body: GridView.count(
        crossAxisCount: 2,
        padding: EdgeInsets.all(16),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: [
          _card(Icons.wallet, 'المدفوعات', soon),
          _card(Icons.warning_amber, 'تحتاج تدخل', soon),
          _card(Icons.warehouse_outlined, 'المستودعات', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BlocProvider.value(
                  value: cubit,
                  child: WarehousesView(),
                ),
              ),
            );
          }),
          _card(Icons.group_outlined, 'الأدوار والدعوات', soon),
        ],
      ),
    );
  }

  Widget _card(IconData icon, String title, VoidCallback onTap) {
    return Card(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: AppColors.orange),
            SizedBox(height: 12),
            Text(title, style: TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}