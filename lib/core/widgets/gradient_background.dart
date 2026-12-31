import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';

class GradientBackground extends StatelessWidget {
  const GradientBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.center,
          colors: [
            AppColors.orangeSoft.withValues(alpha: 0.6),
            AppColors.background,
          ],
        ),
      ),
      child: child,
    );
  }
}