import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/widgets/gradient_background.dart';
import 'package:waslha/features/auth/presentation/view/invite_code_view.dart';
import 'package:waslha/features/auth/presentation/view/manager/login_cubit/login_cubit.dart';
import 'package:waslha/features/auth/presentation/view/manager/login_cubit/login_state.dart';
import 'package:waslha/features/auth/presentation/view/role_navigation.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key, this.showWelcome = false});

  final bool showWelcome;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(context.read<AuthRepository>()),
      child: _LoginBody(showWelcome: showWelcome),
    );
  }
}

class _LoginBody extends StatefulWidget {
  const _LoginBody({required this.showWelcome});

  final bool showWelcome;

  @override
  State<_LoginBody> createState() => _LoginBodyState();
}

class _LoginBodyState extends State<_LoginBody> {
  late bool isWelcome = widget.showWelcome;

  void showLogin() {
    setState(() {
      isWelcome = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GradientBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  child: isWelcome
                      ? Align(
                          alignment: Alignment.topLeft,
                          child: TextButton(
                            onPressed: showLogin,
                            child: const Text(
                              'تخطي',
                              style: TextStyle(color: AppColors.muted),
                            ),
                          ),
                        )
                      : null,
                ),
                Expanded(
                  child: Center(
                    child: Lottie.asset(
                      'assets/animations/onboarding_scooter.json',
                      repeat: false,
                      width: 280,
                    ),
                  ),
                ),
                SizedBox(
                  height: 240,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 400),
                    child: isWelcome ? buildWelcome() : buildLogin(),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildWelcome() {
    return Column(
      key: const ValueKey('welcome'),
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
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
          'اطلب من صفحتك أو مكانك المفضل ووصّلها لعندك بكل سهولة',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 15, color: AppColors.muted),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: showLogin,
            child: const Text('ابدأ الآن'),
          ),
        ),
      ],
    );
  }

  Widget buildLogin() {
    return BlocConsumer<LoginCubit, LoginState>(
      key: const ValueKey('login'),
      listener: (context, state) {
        if (state is LoginFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
        if (state is LoginSuccess) {
          goToRoleHome(context, state.user.role);
        }
      },
      builder: (context, state) {
        final isLoading = state is LoginLoading;

        return Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text(
              'وصّلها',
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  disabledBackgroundColor: AppColors.orange,
                ),
                onPressed: isLoading
                    ? null
                    : () => context.read<LoginCubit>().signInWithGoogle(),
                child: isLoading
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          color: Colors.white,
                        ),
                      )
                    : buildGoogleLabel(),
              ),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const InviteCodeView()),
                );
              },
              child: const Text('دخول بكود دعوة'),
            ),
          ],
        );
      },
    );
  }

  Widget buildGoogleLabel() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          width: 32,
          height: 32,
          padding: const EdgeInsets.all(6),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Image.asset('assets/icons/google_logo.png'),
        ),
        const SizedBox(width: 12),
        const Text('الدخول بحساب Google'),
      ],
    );
  }
}