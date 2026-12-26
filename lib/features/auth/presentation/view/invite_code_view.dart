import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/auth/presentation/view/manager/invite_cubit/invite_state.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';
import 'package:waslha/features/auth/presentation/view/manager/invite_cubit/invite_cubit.dart';

class InviteCodeView extends StatelessWidget {
  const InviteCodeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => InviteCubit(context.read<AuthRepository>()),
      child: const _InviteCodeBody(),
    );
  }
}

class _InviteCodeBody extends StatefulWidget {
  const _InviteCodeBody();

  @override
  State<_InviteCodeBody> createState() => _InviteCodeBodyState();
}

class _InviteCodeBodyState extends State<_InviteCodeBody> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('دخول بكود دعوة')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: BlocConsumer<InviteCubit, InviteState>(
            listener: (context, state) {
              if (state is InviteFailure) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(SnackBar(content: Text(state.message)));
              }
              if (state is InviteSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('تم الدخول بنجاح: ${state.role}')),
                );
              }
            },
            builder: (context, state) {
              final isLoading = state is InviteLoading;

              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextField(
                    controller: _codeController,
                    textAlign: TextAlign.center,
                    decoration: const InputDecoration(labelText: 'كود الدعوة'),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () => context.read<InviteCubit>().checkCode(
                            _codeController.text.trim(),
                          ),
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('تأكيد'),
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
