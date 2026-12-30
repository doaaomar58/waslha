import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/features/driver/data/driver_route.dart';
import 'package:waslha/features/driver/presentation/view/manager/collection_cubit/collection_cubit.dart';
import 'package:waslha/features/driver/presentation/view/manager/collection_cubit/collection_state.dart';

void showCashSheet(BuildContext context, CurrentDelivery delivery) {
  final cubit = context.read<CollectionCubit>();
  final state = cubit.state;
  final reasons = state is CollectionSuccess
      ? state.collection.reasons
      : <String>[];
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (_) => CashSheet(
      cubit: cubit,
      delivery: delivery,
      reasons: reasons,
    ),
  );
}

class CashSheet extends StatefulWidget {
  final CollectionCubit cubit;
  final CurrentDelivery delivery;
  final List<String> reasons;

  const CashSheet({
    super.key,
    required this.cubit,
    required this.delivery,
    required this.reasons,
  });

  @override
  State<CashSheet> createState() => _CashSheetState();
}

class _CashSheetState extends State<CashSheet> {
  final _amount = TextEditingController();
  bool _isDifferent = false;
  String _reason = '';

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _send(Future<void> Function() action) {
    Navigator.pop(context);
    action();
  }

  @override
  Widget build(BuildContext context) {
    final delivery = widget.delivery;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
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
          if (_isDifferent) ...[
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: 'المبلغ المستلم'),
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final reason in widget.reasons)
                  ChoiceChip(
                    label: Text(reason),
                    selected: _reason == reason,
                    onSelected: (_) => setState(() => _reason = reason),
                  ),
              ],
            ),
          ],
          SizedBox(height: 12),
          ElevatedButton(
            onPressed: () => _send(
                  () => _isDifferent
                  ? widget.cubit.reportDifference(
                delivery.orderId,
                int.tryParse(_amount.text) ?? -1,
                _reason,
              )
                  : delivery.isPaid
                  ? widget.cubit.confirmDelivery(delivery.orderId)
                  : widget.cubit
                  .confirmCash(delivery.orderId, delivery.amount),
            ),
            child: Text(
              _isDifferent
                  ? 'إرسال للأدمن'
                  : delivery.isPaid
                  ? 'تأكيد التسليم'
                  : 'استلمت المبلغ',
            ),
          ),
          if (!delivery.isPaid)
            TextButton(
              onPressed: () => setState(() => _isDifferent = !_isDifferent),
              child: Text(_isDifferent ? 'رجوع' : 'المبلغ مختلف؟'),
            ),
        ],
      ),
    );
  }
}