import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/driver/data/driver_route.dart';
import 'package:waslha/features/driver/presentation/view/manager/route_cubit/route_cubit.dart';

class StopBadge extends StatelessWidget {
  final RouteStop stop;

  const StopBadge({super.key, required this.stop});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 14,
      backgroundColor: switch (stop.state) {
        StopState.done => AppColors.green,
        StopState.current => AppColors.orange,
        StopState.pending => AppColors.ink,
      },
      child: Text(
        stop.number.isEmpty ? '■' : stop.number,
        style: TextStyle(color: Colors.white),
      ),
    );
  }
}

class StopTile extends StatelessWidget {
  final RouteStop stop;

  const StopTile({super.key, required this.stop});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<RouteCubit>();
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: StopBadge(stop: stop),
            title: Text(stop.title),
            subtitle: Text(stop.subtitle),
            trailing: Text(stop.badge),
          ),
          if (stop.state == StopState.current)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                if (stop.phone.isNotEmpty) ...[
                  TextButton.icon(
                    onPressed: () => cubit.call(stop.phone),
                    icon: Icon(Icons.call),
                    label: Text('اتصال'),
                  ),
                  TextButton.icon(
                    onPressed: () => cubit.whatsapp(stop.phone),
                    icon: Icon(Icons.chat),
                    label: Text('واتساب'),
                  ),
                ],
                TextButton.icon(
                  onPressed: () =>
                      cubit.navigate(stop.latitude, stop.longitude),
                  icon: Icon(Icons.navigation),
                  label: Text('تنقّل'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}