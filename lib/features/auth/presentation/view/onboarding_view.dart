import 'package:material_ui/material_ui.dart';
import 'package:lottie/lottie.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/auth/presentation/view/login_view.dart';

class OnboardingView extends StatelessWidget {
  const OnboardingView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: TextButton(
                  onPressed: () => _goToLogin(context),
                  child: const Text(
                    'تخطي',
                    style: TextStyle(color: AppColors.muted, fontSize: 15),
                  ),
                ),
              ),
              const Spacer(),
              Lottie.asset(
                'assets/animations/onboarding_scooter.json',
                repeat: false,
                width: 280,
              ),
              const SizedBox(height: 32),
              const Text(
                'وصّلها إلك بأسرع وقت',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'اطلب من صفحتك مكانك المفضل ووصّلها لعندك بكل سهولة',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: AppColors.muted),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _goToLogin(context),
                  child: const Text('ابدأ الآن'),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );

  }

  void _goToLogin(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginView()),
    );
  }
}