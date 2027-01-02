import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/features/orders/presentation/view/manager/alerts_cubit/alerts_cubit.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class AlertsView extends StatelessWidget {
  final bool isAttention;

  AlertsView({super.key, required this.isAttention});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        final repository = context.read<OrderRepository>();
        return AlertsCubit(
          isAttention
              ? repository.watchAttention()
              : repository.watchAlerts(),
        );
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(isAttention ? 'تحتاج تدخل' : 'الإشعارات'),
        ),
        body: BlocBuilder<AlertsCubit, AlertsState>(
          builder: (context, state) => switch (state) {
            AlertsLoading() => Center(child: CircularProgressIndicator()),
            AlertsFailure() => Center(child: Text(state.message)),
            AlertsSuccess() => state.items.isEmpty
                ? Center(child: Text('ما في شي حالياً'))
                : ListView(
              children: [
                for (final item in state.items)
                  ListTile(
                    leading: Icon(
                      isAttention
                          ? Icons.warning_amber
                          : Icons.notifications_outlined,
                    ),
                    title: Text(item.title),
                    subtitle: Text(item.body),
                  ),
              ],
            ),
          },
        ),
      ),
    );
  }
}