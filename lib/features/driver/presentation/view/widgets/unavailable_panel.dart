import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';

class UnavailablePanel extends StatelessWidget {
  final VoidCallback onStart;

  const UnavailablePanel({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 32),
        CustomPaint(size: Size(180, 180), painter: CourierPainter()),
        SizedBox(height: 16),
        Text(
          'أنت غير متاح',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        Text(
          'ما رح توصلك طلبات جديدة لحد ما تشغّل التوفر',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted),
        ),
        SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(onPressed: onStart, child: Text('ابدأ العمل')),
        ),
      ],
    );
  }
}

class CourierPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint fill(Color color) => Paint()..color = color;
    RRect box(double l, double t, double w, double h, double r) =>
        RRect.fromLTRBR(l, t, l + w, t + h, Radius.circular(r));

    canvas.drawCircle(Offset(90, 90), 85, fill(AppColors.orangeSoft));
    canvas.drawRRect(box(5, 40, 50, 18, 9), fill(Colors.white));
    canvas.drawCircle(Offset(28, 40), 13, fill(Colors.white));
    canvas.drawRRect(box(52, 92, 76, 70, 24), fill(AppColors.orange));
    canvas.drawCircle(Offset(90, 65), 24, fill(Color(0xFFF2B98C)));
    canvas.drawRRect(box(66, 34, 48, 22, 11), fill(AppColors.orange));
    canvas.drawRRect(box(96, 50, 28, 7, 3), fill(AppColors.orange));
    canvas.drawCircle(Offset(82, 67), 2.5, fill(AppColors.ink));
    canvas.drawCircle(Offset(98, 67), 2.5, fill(AppColors.ink));
    canvas.drawRRect(box(64, 106, 52, 42, 5), fill(Color(0xFFD9A066)));
    canvas.drawRRect(box(85, 106, 10, 42, 0), fill(Color(0xFFF3D2A2)));
    canvas.drawCircle(Offset(64, 130), 8, fill(Color(0xFFF2B98C)));
    canvas.drawCircle(Offset(116, 130), 8, fill(Color(0xFFF2B98C)));
  }

  @override
  bool shouldRepaint(CourierPainter oldDelegate) => false;
}