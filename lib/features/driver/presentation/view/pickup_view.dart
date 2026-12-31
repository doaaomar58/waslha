import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/driver/data/driver_route.dart';
import 'package:waslha/features/driver/presentation/view/manager/route_cubit/route_cubit.dart';
import 'package:waslha/features/driver/presentation/view/manager/route_cubit/route_state.dart';

class PickupView extends StatelessWidget {
  const PickupView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RouteCubit>();
    return Scaffold(
      appBar: AppBar(title: Text('استلام من المستودع'), centerTitle: true),
      body: BlocConsumer<RouteCubit, RouteState>(
        listenWhen: (_, state) =>
        state is RouteSuccess && state.route.isPickedUp,
        listener: (context, state) => Navigator.pop(context),
        buildWhen: (_, state) => state is RouteSuccess,
        builder: (context, state) {
          if (state is! RouteSuccess) {
            return Center(child: CircularProgressIndicator());
          }
          final route = state.route;
          return Column(
            children: [
              ListTile(
                leading: Icon(Icons.warehouse, color: AppColors.orange),
                title: Text(
                  route.warehouseName,
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text('علّم كل طرد استلمته'),
                trailing: Chip(
                  label: Text(route.checkedText),
                  backgroundColor: AppColors.orangeSoft,
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final parcel in route.parcels) _parcel(cubit, parcel),
                  ],
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: route.canConfirm ? cubit.confirmPickup : null,
                      child: Text(
                        route.canConfirm
                            ? 'تأكيد الاستلام'
                            : 'علّم كل الطرود لتأكيد الاستلام',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _parcel(RouteCubit cubit, Parcel parcel) {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: parcel.isChecked ? AppColors.orange : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: ListTile(
        onTap: () => cubit.toggleParcel(parcel.orderId),
        leading: Text('📦', style: TextStyle(fontSize: 28)),
        title: Text(
          parcel.code,
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text(parcel.subtitle),
        trailing: Checkbox(
          value: parcel.isChecked,
          activeColor: AppColors.orange,
          onChanged: (_) => cubit.toggleParcel(parcel.orderId),
        ),
      ),
    );
  }
}