import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/features/driver/data/driver_collection.dart';

class DeliverySuccessView extends StatelessWidget {
  final DeliveryReceipt receipt;

  const DeliverySuccessView({super.key, required this.receipt});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Spacer(),
              Icon(Icons.check_circle, size: 96, color: AppColors.green),
              Text(
                'تم التسليم',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28),
              ),
              Text(receipt.remainingText, textAlign: TextAlign.center),
              ListTile(title: Text('الطلب'), trailing: Text(receipt.code)),
              ListTile(
                title: Text('المبلغ المحصّل'),
                trailing: Text(MoneyFormatter.format(receipt.amount)),
              ),
              ListTile(
                title: Text('وقت التسليم'),
                trailing: Text(receipt.time),
              ),
              Spacer(),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('رجوع للمسار'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}