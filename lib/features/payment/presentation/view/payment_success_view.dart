import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';
import 'package:waslha/core/widgets/gradient_background.dart';
import 'package:waslha/features/payment/presentation/view/widgets/payment_cards.dart';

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
                          buildPicture(),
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
                          buildDetailsCard(),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('التتبع لسا ما جهز')),
                      );
                    },
                    icon: const Icon(Icons.local_shipping_outlined),
                    label: const Text('تتبّع طلبك'),
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.popUntil(context, (route) => route.isFirst),
                  child: const Text(
                    'الرجوع للرئيسية',
                    style: TextStyle(color: AppColors.ink),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildPicture() {
    return Container(
      width: 200,
      height: 200,
      decoration: const BoxDecoration(
        color: AppColors.orangeSoft,
        shape: BoxShape.circle,
      ),
      child: const Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 96, color: AppColors.orange),
          Positioned(
            top: 32,
            right: 32,
            child: CircleAvatar(
              radius: 28,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.green,
                child: Icon(Icons.check, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildDetailsCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: whiteCardDecoration(Colors.white),
      child: Column(
        children: [
          buildRow('رقم الطلب', orderId),
          const SizedBox(height: 16),
          buildRow('التسليم المتوقع', expectedDelivery),
          const SizedBox(height: 16),
          buildRow(
            isCash ? 'المبلغ المطلوب' : 'المبلغ المدفوع',
            MoneyFormatter.format(amount),
          ),
        ],
      ),
    );
  }

  Widget buildRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(color: AppColors.muted)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }
}