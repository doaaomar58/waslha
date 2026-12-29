import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/utils/money_formatter.dart';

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
    const muted = TextStyle(color: Colors.white70);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(32),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('المبلغ المطلوب', style: muted),
              Chip(label: Text(orderId)),
            ],
          ),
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
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: const Icon(Icons.location_on_outlined, color: AppColors.orange),
        title: const Text(
          'التوصيل إلى',
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        subtitle: Text(address),
        trailing: TextButton(onPressed: onEdit, child: const Text('تعديل')),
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
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: BorderSide(
          color: isSelected ? AppColors.orange : Colors.white,
          width: 2,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(
          icon,
          color: isSelected ? AppColors.orange : AppColors.muted,
        ),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(
          isSelected ? Icons.check_circle : Icons.circle_outlined,
          color: isSelected ? AppColors.orange : AppColors.line,
        ),
      ),
    );
  }
}