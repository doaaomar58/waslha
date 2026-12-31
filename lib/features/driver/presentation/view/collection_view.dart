import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/features/driver/presentation/view/manager/collection_cubit/collection_cubit.dart';
import 'package:waslha/features/driver/presentation/view/manager/collection_cubit/collection_state.dart';
import 'package:waslha/features/driver/repository/driver_repository.dart';

class CollectionView extends StatelessWidget {
  final String driverId;

  const CollectionView({super.key, required this.driverId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          CollectionCubit(context.read<DriverRepository>(), driverId),
      child: Scaffold(
        appBar: AppBar(title: Text('التحصيل')),
        body: BlocBuilder<CollectionCubit, CollectionState>(
          buildWhen: (_, state) => state is! CollectionFailure,
          builder: (context, state) {
            if (state is! CollectionSuccess) {
              return Center(child: CircularProgressIndicator());
            }
            final data = state.collection;
            return ListView(
              padding: EdgeInsets.all(16),
              children: [
                Card(
                  color: AppColors.ink,
                  child: ListTile(
                    textColor: Colors.white,
                    title: Text(MoneyFormatter.format(data.cashInHand)),
                    subtitle: Text(
                      '${data.summaryText}\nمتبقي '
                          '${MoneyFormatter.format(data.remaining)}',
                    ),
                  ),
                ),
                for (final item in data.items)
                  ListTile(
                    leading: Icon(
                      item.isCollected ? Icons.check : Icons.access_time,
                    ),
                    title: Text(item.code),
                    subtitle: Text(item.customerName),
                    trailing: Text(MoneyFormatter.format(item.amount)),
                  ),
                ElevatedButton(
                  onPressed: data.canHandover
                      ? context.read<CollectionCubit>().handover
                      : null,
                  child: Text('تسليم النقدية للأدمن'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}