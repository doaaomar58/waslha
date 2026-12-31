import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/features/driver/data/driver_route.dart';
import 'package:waslha/features/driver/presentation/view/manager/collection_cubit/collection_cubit.dart';

void showCashSheet(BuildContext context, CurrentDelivery delivery) {
  final cubit = context.read<CollectionCubit>();
  showModalBottomSheet(
    context: context,
    builder: (_) => CashSheet(cubit: cubit, delivery: delivery),
  );
}

class CashSheet extends StatelessWidget {
  final CollectionCubit cubit;
  final CurrentDelivery delivery;

  const CashSheet({super.key, required this.cubit, required this.delivery});

  void _send(BuildContext context, Future<void> Function() action) {
    Navigator.pop(context);
    action();
  }

  Future<void> _askNotDelivered(BuildContext context) async {
    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('ما تم التسليم'),
        content: Text('رح ينلغى الطلب، متأكد؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text('رجوع'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text('إلغاء الطلب'),
          ),
        ],
      ),
    );
    if (isConfirmed == true && context.mounted) {
      _send(context, () => cubit.confirmNotDelivered(delivery.orderId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(delivery.title),
          Text(
            delivery.isPaid
                ? 'الطلب مدفوع'
                : MoneyFormatter.format(delivery.amount),
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 32),
          ),
          SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => _send(
              context,
              () => delivery.isPaid
                  ? cubit.confirmDelivery(delivery.orderId)
                  : cubit.confirmCash(delivery.orderId, delivery.amount),
            ),
            child: Text(delivery.isPaid ? 'تأكيد التسليم' : 'استلمت المبلغ'),
          ),
          if (!delivery.isPaid)
            TextButton(
              onPressed: () => _askNotDelivered(context),
              child: Text('ما تم التسليم'),
            ),
        ],
      ),
    );
  }
}