import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';

class DriverNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;
  final VoidCallback onRoute;
  final VoidCallback onNavigate;

  const DriverNavBar({
    super.key,
    required this.index,
    required this.onSelect,
    required this.onRoute,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: EdgeInsets.all(12),
        padding: EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _item(Icons.home_outlined, 'الرئيسية', index == 0, () => onSelect(0)),
            _item(Icons.route, 'مساري', false, onRoute),
            FloatingActionButton(
              heroTag: 'navigate',
              shape: CircleBorder(),
              backgroundColor: AppColors.orange,
              onPressed: onNavigate,
              child: Icon(Icons.navigation, color: Colors.white),
            ),
            _item(
              Icons.account_balance_wallet_outlined,
              'التحصيل',
              index == 1,
                  () => onSelect(1),
            ),
            _item(Icons.person_outline, 'حسابي', index == 2, () => onSelect(2)),
          ],
        ),
      ),
    );
  }

  Widget _item(IconData icon, String label, bool selected, VoidCallback onTap) {
    final color = selected ? Colors.white : AppColors.muted;
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          Text(label, style: TextStyle(color: color, fontSize: 11)),
        ],
      ),
    );
  }
}