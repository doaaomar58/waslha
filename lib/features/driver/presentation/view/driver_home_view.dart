import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/features/driver/data/driver_home.dart';
import 'package:waslha/features/driver/presentation/view/account_view.dart';
import 'package:waslha/features/driver/presentation/view/collection_view.dart';
import 'package:waslha/features/driver/presentation/view/manager/availability_cubit/availability_cubit.dart';
import 'package:waslha/features/driver/presentation/view/manager/availability_cubit/availability_state.dart';
import 'package:waslha/features/driver/presentation/view/manager/route_cubit/route_cubit.dart';
import 'package:waslha/features/driver/presentation/view/manager/route_cubit/route_state.dart';
import 'package:waslha/features/driver/presentation/view/route_view.dart';
import 'package:waslha/features/driver/presentation/view/widgets/driver_nav_bar.dart';
import 'package:waslha/features/driver/presentation/view/widgets/home_cards.dart';
import 'package:waslha/features/driver/presentation/view/widgets/home_panels.dart';
import 'package:waslha/features/driver/repository/driver_repository.dart';

class DriverHomeView extends StatefulWidget {
  final String driverId;

  const DriverHomeView({super.key, this.driverId = 'd1'});

  @override
  State<DriverHomeView> createState() => _DriverHomeViewState();
}

class _DriverHomeViewState extends State<DriverHomeView> {
  int _index = 0;

  void _select(int index) => setState(() => _index = index);

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => AvailabilityCubit(
            context.read<DriverRepository>(),
            widget.driverId,
          ),
        ),
        BlocProvider(
          lazy: false,
          create: (context) =>
              RouteCubit(context.read<DriverRepository>(), widget.driverId),
        ),
      ],
      child: BlocListener<RouteCubit, RouteState>(
        listener: (context, state) {
          if (state is RouteFailure) {
            _showMessage(context, state.message);
          }
        },
        child: BlocConsumer<AvailabilityCubit, AvailabilityState>(
          listener: (context, state) {
            if (state is AvailabilityFailure) {
              _showMessage(context, state.message);
            }
          },
          buildWhen: (_, state) => state is! AvailabilityFailure,
          builder: (context, state) {
            if (state is! AvailabilitySuccess) {
              return Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            return Scaffold(
              body: SafeArea(
                child: IndexedStack(
                  index: _index,
                  children: [
                    _home(state.home),
                    CollectionView(driverId: widget.driverId),
                    AccountView(
                      name: state.home.driverName,
                      onCollection: () => _select(1),
                    ),
                  ],
                ),
              ),
              bottomNavigationBar: DriverNavBar(
                index: _index,
                onSelect: _select,
                onRoute: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RouteView(driverId: widget.driverId),
                  ),
                ),
                onNavigate: context.read<RouteCubit>().navigateToCurrent,
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _home(DriverHome home) {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        DriverHeader(name: home.driverName, isAvailable: home.isAvailable),
        SizedBox(height: 16),
        if (home.summary != null && home.isAvailable)
          RouteSummaryCard(summary: home.summary!),
        SizedBox(height: 16),
        HomePanel(home: home),
      ],
    );
  }
}