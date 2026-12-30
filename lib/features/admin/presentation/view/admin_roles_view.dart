import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/features/admin/presentation/view/manager/invites_cubit/invites_cubit.dart';
import 'package:waslha/features/admin/presentation/view/manager/invites_cubit/invites_state.dart';
import 'package:waslha/features/admin/presentation/view/manager/roles_cubit/roles_cubit.dart';
import 'package:waslha/features/admin/presentation/view/manager/roles_cubit/roles_state.dart';
import 'package:waslha/features/admin/repository/admin_repository.dart';
import 'package:waslha/features/auth/data/app_user.dart';
import 'package:waslha/features/payment/presentation/view/admin_payments_view.dart';

class AdminRolesView extends StatelessWidget {
  const AdminRolesView({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => RolesCubit(context.read<AdminRepository>()),
        ),
        BlocProvider(
          create: (context) => InvitesCubit(context.read<AdminRepository>()),
        ),
      ],
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('الأدوار والدعوات'),
            actions: [
              IconButton(
                icon: const Icon(Icons.payments_outlined),
                tooltip: 'المدفوعات',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminPaymentsView(),
                    ),
                  );
                },
              ),
            ],
            bottom: const TabBar(
              tabs: [
                Tab(text: 'السائقين'),
                Tab(text: 'الأدمن'),
                Tab(text: 'الدعوات'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _usersTab(UserRole.driver),
              _usersTab(UserRole.admin),
              _invitesTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _usersTab(UserRole role) {
    return BlocBuilder<RolesCubit, RolesState>(
      builder: (context, state) {
        if (state is RolesFailure) {
          return Center(child: Text(state.message));
        }
        if (state is! RolesSuccess) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          children: [
            for (final user in state.users)
              if (user.role == role)
                ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.person)),
                  title: Text(user.name),
                  subtitle: Text(user.email),
                ),
          ],
        );
      },
    );
  }

  Widget _invitesTab() {
    return BlocConsumer<InvitesCubit, InvitesState>(
      listener: (context, state) {
        if (state is InvitesFailure) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      buildWhen: (previous, current) => current is! InvitesFailure,
      builder: (context, state) {
        if (state is! InvitesSuccess) {
          return const Center(child: CircularProgressIndicator());
        }
        final cubit = context.read<InvitesCubit>();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ElevatedButton(
              onPressed: () => cubit.createInvite(UserRole.driver),
              child: const Text('إنشاء كود سائق'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => cubit.createInvite(UserRole.admin),
              child: const Text('إنشاء كود أدمن'),
            ),
            for (final invite in state.invites)
              ListTile(
                title: Text(invite.code),
                subtitle: Text(
                  '${invite.role == UserRole.admin ? 'أدمن' : 'سائق'} · '
                  '${invite.used ? 'استُخدم' : 'غير مستخدم'}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.copy),
                  onPressed: () => Clipboard.setData(
                    ClipboardData(text: invite.code),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}