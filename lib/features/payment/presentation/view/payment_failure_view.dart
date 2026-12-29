import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/payment/data/payment_model.dart';

class PaymentFailureView extends StatelessWidget {
  const PaymentFailureView({super.key, required this.orderId});

  final String orderId;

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
                backgroundColor: AppColors.red,
                child: Icon(Icons.close, size: 56, color: Colors.white),
              ),
              const SizedBox(height: 24),
              const Text(
                'ما تمت عملية الدفع',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'تأكد من بيانات الدفع وجرّب مرة ثانية. طلبك $orderId لسا محفوظ.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.muted),
              ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: () =>
                    Navigator.pop(context, PaymentMethod.electronic),
                icon: const Icon(Icons.refresh),
                label: const Text('حاول مرة ثانية'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, PaymentMethod.cash),
                icon: const Icon(Icons.payments_outlined),
                label: const Text('الدفع عند الاستلام'),
              ),
              TextButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('التواصل لسا ما جهز')),
                  );
                },
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('تواصل مع البائع'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}