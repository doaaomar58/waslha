import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';

BoxDecoration whiteCardDecoration(Color borderColor) {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    border: Border.all(color: borderColor, width: 2),
    boxShadow: [
      BoxShadow(
        color: AppColors.ink.withValues(alpha: 0.05),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ],
  );
}

class IconBox extends StatelessWidget {
  const IconBox({super.key, required this.icon, required this.isActive});

  final IconData icon;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: isActive ? AppColors.orangeSoft : AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(icon, color: isActive ? AppColors.orange : AppColors.muted),
    );
  }
}

class AmountCard extends StatelessWidget {
  const AmountCard({
    super.key,
    required this.orderId,
    required this.amount,
    required this.orderPrice,
    required this.isUrgent,
  });

  final String orderId;
  final int amount;
  final int orderPrice;
  final bool isUrgent;

  @override
  Widget build(BuildContext context) {
    const muted = TextStyle(color: Colors.white70, fontSize: 13);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('المبلغ المطلوب', style: muted),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.darkSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  orderId,
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            MoneyFormatter.format(amount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Divider(color: AppColors.darkSurface, height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(isUrgent ? 'توصيل مستعجل' : 'توصيل عادي', style: muted),
              Text(
                'سعر الطلب ${MoneyFormatter.format(orderPrice)}',
                style: muted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class AddressCard extends StatelessWidget {
  const AddressCard({super.key, required this.address, required this.onEdit});

  final String address;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: whiteCardDecoration(Colors.white),
      child: Row(
        children: [
          const IconBox(icon: Icons.location_on_outlined, isActive: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'التوصيل إلى',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
                Text(
                  address,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onEdit,
            child: const Text(
              'تعديل',
              style: TextStyle(color: AppColors.orange),
            ),
          ),
        ],
      ),
    );
  }
}

class MethodCard extends StatelessWidget {
  const MethodCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: whiteCardDecoration(
          isSelected ? AppColors.orange : Colors.white,
        ),
        child: Row(
          children: [
            IconBox(icon: icon, isActive: isSelected),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppColors.muted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? AppColors.orange : AppColors.line,
            ),
          ],
        ),
      ),
    );
  }
}