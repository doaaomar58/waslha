import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';

class PaymentSuccessView extends StatelessWidget {
  const PaymentSuccessView({
    super.key,
    required this.orderId,
    required this.amount,
    required this.expectedDelivery,
    required this.isCash,
  });

  final String orderId;
  final int amount;
  final String expectedDelivery;
  final bool isCash;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(),
              const CircleAvatar(
                radius: 56,
                backgroundColor: AppColors.green,
                child: Icon(Icons.check, size: 56, color: Colors.white),
              ),
              const SizedBox(height: 24),
              Text(
                isCash ? 'تم تأكيد طلبك' : 'تم الدفع بنجاح',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'طلبك صار جاهز للتجهيز، وبنبعتلك إشعار لما يطلع السائق.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
              const SizedBox(height: 24),
              Card(
                color: Colors.white,
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('رقم الطلب'),
                      trailing: Text(orderId),
                    ),
                    ListTile(
                      title: const Text('التسليم المتوقع'),
                      trailing: Text(expectedDelivery),
                    ),
                    ListTile(
                      title: Text(
                        isCash ? 'المبلغ المطلوب' : 'المبلغ المدفوع',
                      ),
                      trailing: Text(MoneyFormatter.format(amount)),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('التتبع لسا ما جهز')),
                  );
                },
                child: const Text('تتبّع طلبك'),
              ),
              TextButton(
                onPressed: () =>
                    Navigator.popUntil(context, (route) => route.isFirst),
                child: const Text('الرجوع للرئيسية'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}