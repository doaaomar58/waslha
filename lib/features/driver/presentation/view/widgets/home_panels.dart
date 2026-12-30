import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/features/driver/data/driver_home.dart';
import 'package:waslha/features/driver/presentation/view/manager/availability_cubit/availability_cubit.dart';
import 'package:waslha/features/driver/presentation/view/widgets/unavailable_panel.dart';

class HomePanel extends StatelessWidget {
  final DriverHome home;

  const HomePanel({super.key, required this.home});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AvailabilityCubit>();
    return switch (home.status) {

      DriverStatus.unavailable => UnavailablePanel(
        onStart: () => cubit.setAvailable(true),
      ),
      DriverStatus.locationOff => _message(
        Icons.location_off,
        'الموقع متوقف',
        'شغّل الموقع واسمح للتطبيق باستخدامه',
        button: 'فتح الإعدادات',
        onPressed: cubit.openLocationSettings,
      ),
      DriverStatus.searching => _message(
        Icons.local_shipping,
        'عم نبحث عن طلبات قريبة',
        'خليك متصل، رح يوصلك إشعار أول ما ينزل طلب',
      ),
      DriverStatus.offerMissed => _message(
        Icons.access_time,
        'راح الطلب',
        'انتهى الوقت أو قبله سائق آخر',
      ),
      DriverStatus.offer => _offer(cubit, home.offer!),
      DriverStatus.busy => SizedBox.shrink(),
    };
  }

  Widget _message(
      IconData icon,
      String title,
      String body, {
        String? button,
        VoidCallback? onPressed,
      }) {
    return Column(
      children: [
        SizedBox(height: 48),
        CircleAvatar(
          radius: 56,
          backgroundColor: AppColors.orangeSoft,
          child: Icon(icon, size: 48, color: AppColors.orange),
        ),
        SizedBox(height: 16),
        Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        Text(body, textAlign: TextAlign.center),
        SizedBox(height: 16),
        if (button != null)
          ElevatedButton(onPressed: onPressed, child: Text(button)),
      ],
    );
  }

  Widget _offer(AvailabilityCubit cubit, OrderOffer offer) {
    return Card(
      color: Colors.white,
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text(offer.code, style: TextStyle(fontSize: 20)),
                Spacer(),
                Text(offer.timeLeft),
              ],
            ),
            LinearProgressIndicator(value: offer.progress),
            SizedBox(height: 8),
            Text(
              '${offer.isUrgent ? 'مستعجل · ' : ''}'
                  'كاش ${MoneyFormatter.format(offer.amount)}',
            ),
            Text('${offer.from} ← ${offer.to}'),
            Text(offer.details, style: TextStyle(color: AppColors.muted)),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: cubit.acceptOffer,
              child: Text('قبول الطلب'),
            ),
            TextButton(onPressed: cubit.ignoreOffer, child: Text('تجاهل')),
          ],
        ),
      ),
    );
  }
}