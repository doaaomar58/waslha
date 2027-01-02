import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/features/driver/data/driver_home.dart';
import 'package:waslha/features/driver/presentation/view/manager/availability_cubit/availability_cubit.dart';

import '../route_view.dart';

class DriverHeader extends StatelessWidget {
  final String name;
  final bool isAvailable;

  const DriverHeader({super.key, required this.name, required this.isAvailable});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          backgroundColor: AppColors.orangeSoft,
          child: Icon(Icons.person, color: AppColors.orange),
        ),
        SizedBox(width: 8),
        Text('أهلاً بك\n$name'),
        Spacer(),
        Text(isAvailable ? 'متاح للعمل' : 'غير متاح'),
        Switch(
          value: isAvailable,
          activeTrackColor: AppColors.green,
          onChanged: context.read<AvailabilityCubit>().setAvailable,
        ),
      ],
    );
  }
}

class RouteSummaryCard extends StatelessWidget {
  final RouteSummary summary;

  const RouteSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final white = TextStyle(color: Colors.white);
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('مسارك الحالي · ${summary.doneText}', style: white),
          Text(summary.title, style: white.copyWith(fontSize: 20)),
          SizedBox(height: 8),
          LinearProgressIndicator(value: summary.progress),
          SizedBox(height: 8),
          Text(
            'نقدي للتحصيل: ${MoneyFormatter.format(summary.cashTotal)}',
            style: white,
          ),
          SizedBox(height:12),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RouteView(
                  driverId: context.read<AvailabilityCubit>().driverId,
                ),
              ),
            ),
            child: Text('تابع المسار'),
          ),
        ],
      ),
    );
  }

}