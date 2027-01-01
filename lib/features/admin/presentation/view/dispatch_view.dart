import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/features/admin/presentation/view/manager/dispatch_cubit/dispatch_cubit.dart';
import 'package:waslha/features/admin/repository/admin_repository.dart';
import 'package:waslha/features/orders/data/orders_board.dart';
import 'package:waslha/features/orders/presentation/view/manager/orders_board_cubit/orders_board_cubit.dart';
import 'package:waslha/features/orders/presentation/view/manager/orders_board_cubit/orders_board_state.dart';
import 'package:waslha/features/orders/repository/order_repository.dart';

class DispatchView extends StatefulWidget {
  DispatchView({super.key});

  @override
  State<DispatchView> createState() => _DispatchViewState();
}

class _DispatchViewState extends State<DispatchView> {
  final Set<String> _selected = {};

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
          OrdersBoardCubit(context.read<OrderRepository>())
            ..watch(OrdersFilter.waitingDriver),
        ),
        BlocProvider(
          create: (context) => DispatchCubit(context.read<AdminRepository>()),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(title: Text('التوزيع')),
        body: BlocConsumer<DispatchCubit, DispatchState>(
          listener: (context, state) {
            if (state is DispatchFailure) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          buildWhen: (_, state) => state is DispatchSuccess,
          builder: (context, state) {
            final drivers =
            state is DispatchSuccess ? state.drivers : [];
            return BlocBuilder<OrdersBoardCubit, OrdersBoardState>(
              builder: (context, ordersState) {
                if (ordersState is! OrdersBoardSuccess) {
                  return Center(child: CircularProgressIndicator());
                }
                return ListView(
                  children: [
                    for (final order in ordersState.board.orders)
                      CheckboxListTile(
                        value: _selected.contains(order.id),
                        title: Text(order.code),
                        subtitle: Text(order.customerName),
                        onChanged: (value) => setState(
                              () => value == true
                              ? _selected.add(order.id)
                              : _selected.remove(order.id),
                        ),
                      ),
                    Divider(),
                    for (final driver in drivers)
                      ListTile(
                        leading: Icon(Icons.delivery_dining),
                        title: Text(driver.name),
                        trailing: TextButton(
                          onPressed: () {
                            context
                                .read<DispatchCubit>()
                                .assign(_selected.toList(), driver.id);
                            setState(_selected.clear);
                          },
                          child: Text('توزيع'),
                        ),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}