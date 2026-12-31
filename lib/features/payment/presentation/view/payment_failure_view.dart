import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/widgets/gradient_background.dart';
import 'package:waslha/features/payment/data/payment_model.dart';

class PaymentFailureView extends StatelessWidget {
  const PaymentFailureView({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 100,
                            backgroundColor: AppColors.red.withValues(
                              alpha: 0.1,
                            ),
                            child: const CircleAvatar(
                              radius: 48,
                              backgroundColor: AppColors.red,
                              child: Icon(
                                Icons.close,
                                size: 48,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            'ما تمت عملية الدفع',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'تأكد من بيانات الدفع وجرّب مرة ثانية. طلبك $orderId لسا محفوظ.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        Navigator.pop(context, PaymentMethod.electronic),
                    icon: const Icon(Icons.refresh),
                    label: const Text('حاول مرة ثانية'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.ink,
                    ),
                    onPressed: () => Navigator.pop(context, PaymentMethod.cash),
                    icon: const Icon(Icons.payments_outlined),
                    label: const Text('الدفع عند الاستلام'),
                  ),
                ),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: AppColors.ink),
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
      ),
    );
  }
}