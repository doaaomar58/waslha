import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/utils/whatsapp_launcher.dart';
import 'package:waslha/features/orders/presentation/view/manager/new_order_cubit/new_order_cubit.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class NewOrderView extends StatefulWidget {
  NewOrderView({super.key});

  @override
  State<NewOrderView> createState() => _NewOrderViewState();
}

class _NewOrderViewState extends State<NewOrderView> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _amount = TextEditingController();
  bool _isUrgent = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _amount.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController controller, String label,
      [TextInputType? type]) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: type,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => NewOrderCubit(context.read<OrderRepository>()),
      child: Scaffold(
        appBar: AppBar(title: Text('طلب جديد')),
        body: BlocConsumer<NewOrderCubit, NewOrderState>(
          listener: (context, state) {
            if (state is NewOrderFailure) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          builder: (context, state) {
            if (state is NewOrderSuccess) {
              final order = state.order;
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('تم إنشاء الطلب'),
                    Text(order.code, style: TextStyle(fontSize: 32)),
                    TextButton.icon(
                      onPressed: () => WhatsappLauncher.open(
                        phone: order.customerPhone,
                        message: 'مرحباً ${order.customerName}، '
                            'كود فاتورتك: ${order.code}',
                      ),
                      icon: Icon(Icons.send),
                      label: Text('إرسال عبر واتساب'),
                    ),
                  ],
                ),
              );
            }
            return ListView(
              padding: EdgeInsets.all(16),
              children: [
                _field(_name, 'اسم الزبون'),
                _field(_phone, 'رقم الهاتف', TextInputType.phone),
                _field(_amount, 'المبلغ', TextInputType.number),
                SwitchListTile(
                  title: Text('طلب مستعجل'),
                  value: _isUrgent,
                  onChanged: (value) => setState(() => _isUrgent = value),
                ),
                ElevatedButton(
                  onPressed: state is NewOrderLoading
                      ? null
                      : () => context.read<NewOrderCubit>().create(
                    _name.text,
                    _phone.text,
                    _amount.text,
                    _isUrgent,
                  ),
                  child: Text('إنشاء الكود'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}