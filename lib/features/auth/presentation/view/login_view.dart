import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/auth/presentation/view/invite_code_view.dart';
import 'package:waslha/features/auth/presentation/view/manager/login_cubit/login_state.dart';
import 'package:waslha/features/auth/presentation/view/role_navigation.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';
import 'package:waslha/features/auth/presentation/view/manager/login_cubit/login_cubit.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginCubit(context.read<AuthRepository>()),
      child: const _LoginBody(),
    );
  }
}

class _LoginBody extends StatelessWidget {
  const _LoginBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: BlocConsumer<LoginCubit, LoginState>(
            listener: (context, state) {
              if (state is LoginFailure) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(state.message)));
              }
              if (state is LoginSuccess) {
                goToRoleHome(context, state.user.role);
              }
            },
            builder: (context, state) {
              final isLoading = state is LoginLoading;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'وصّلها',
                    style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 48),
                  ElevatedButton.icon(
                    onPressed: isLoading
                        ? null
                        : () => context.read<LoginCubit>().signInWithGoogle(),
                    icon: Image.asset(
                      'assets/icons/google_logo.png',
                      height: 24,
                    ),
                    label: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('الدخول بحساب Google'),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const InviteCodeView(),
                        ),
                      );
                    },
                    child: const Text('دخول بكود دعوة'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
