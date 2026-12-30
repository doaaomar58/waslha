import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/driver/data/driver_route.dart';
import 'package:waslha/features/driver/presentation/view/collection_view.dart';
import 'package:waslha/features/driver/presentation/view/delivery_success_view.dart';
import 'package:waslha/features/driver/presentation/view/manager/collection_cubit/collection_cubit.dart';
import 'package:waslha/features/driver/presentation/view/manager/collection_cubit/collection_state.dart';
import 'package:waslha/features/driver/presentation/view/widgets/cash_sheets.dart';
import 'package:waslha/features/driver/presentation/view/manager/route_cubit/route_cubit.dart';
import 'package:waslha/features/driver/presentation/view/manager/route_cubit/route_state.dart';
import 'package:waslha/features/driver/presentation/view/pickup_view.dart';
import 'package:waslha/features/driver/presentation/view/widgets/stop_tile.dart';
import 'package:waslha/features/driver/repository/driver_repository.dart';

class RouteView extends StatelessWidget {
  final String driverId;

  const RouteView({super.key, required this.driverId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              RouteCubit(context.read<DriverRepository>(), driverId),
        ),
        BlocProvider(
          create: (context) =>
              CollectionCubit(context.read<DriverRepository>(), driverId),
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text('مساري اليوم'),
          actions: [
            IconButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => CollectionView(driverId: driverId),
                ),
              ),
              icon: Icon(Icons.account_balance_wallet),
            ),
          ],
        ),
        body: BlocListener<CollectionCubit, CollectionState>(
          listenWhen: (previous, current) =>
          previous is! CollectionLoading &&
              current is CollectionSuccess &&
              current.collection.receipt != null &&
              (previous is! CollectionSuccess ||
                  previous.collection.receipt?.code !=
                      current.collection.receipt?.code),
          listener: (context, state) => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DeliverySuccessView(
                receipt: (state as CollectionSuccess).collection.receipt!,
              ),
            ),
          ),
          child: BlocConsumer<RouteCubit, RouteState>(
            listener: (context, state) {
              if (state is RouteFailure) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(state.message)));
              }
            },
            buildWhen: (_, state) => state is! RouteFailure,
            builder: (context, state) {
              if (state is! RouteSuccess) {
                return Center(child: CircularProgressIndicator());
              }
              return _content(context, state.route);
            },
          ),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, DriverRoute route) {
    final points = [
      for (final stop in route.stops) LatLng(stop.latitude, stop.longitude),
    ];
    return Column(
      children: [
        Expanded(
          child: FlutterMap(
            options: MapOptions(initialCenter: points.first, initialZoom: 13),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.waslha',
              ),
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: points,
                    strokeWidth: 4,
                    color: AppColors.orange,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  for (final stop in route.stops)
                    Marker(
                      point: LatLng(stop.latitude, stop.longitude),
                      child: StopBadge(stop: stop),
                    ),
                ],
              ),
              SimpleAttributionWidget(
                source: Text('OpenStreetMap contributors'),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: EdgeInsets.all(12),
            children: [
              for (final stop in route.stops) StopTile(stop: stop),
            ],
          ),
        ),
        if (route.current != null)
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: ElevatedButton(
                onPressed: () => showCashSheet(context, route.current!),
                child: Text(route.current!.actionLabel),
              ),
            ),
          ),
        if (!route.isPickedUp)
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: ElevatedButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlocProvider.value(
                      value: context.read<RouteCubit>(),
                      child: PickupView(),
                    ),
                  ),
                ),
                child: Text('تأكيد استلام الطرود'),
              ),
            ),
          ),
      ],
    );
  }
}