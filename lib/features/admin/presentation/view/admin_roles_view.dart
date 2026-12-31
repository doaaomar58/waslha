import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/core/widgets/gradient_background.dart';
import 'package:waslha/core/widgets/screen_header.dart';
import 'package:waslha/features/admin/presentation/view/manager/invites_cubit/invites_cubit.dart';
import 'package:waslha/features/admin/presentation/view/manager/invites_cubit/invites_state.dart';
import 'package:waslha/features/admin/presentation/view/manager/roles_cubit/roles_cubit.dart';
import 'package:waslha/features/admin/presentation/view/manager/roles_cubit/roles_state.dart';
import 'package:waslha/features/admin/repository/admin_repository.dart';
import 'package:waslha/features/auth/data/app_user.dart';
import 'package:waslha/features/payment/presentation/view/admin_payments_view.dart';
import 'package:waslha/features/payment/presentation/view/widgets/payment_cards.dart';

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
          body: GradientBackground(
            child: SafeArea(
              child: Column(
                children: [
                  ScreenHeader(
                    title: 'الأدوار والدعوات',
                    action: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.payments_outlined),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AdminPaymentsView(),
                          ),
                        );
                      },
                    ),
                  ),
                  buildTabs(),
                  Expanded(
                    child: TabBarView(
                      children: [
                        buildUsersTab(UserRole.driver),
                        buildUsersTab(UserRole.admin),
                        buildInvitesTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTabs() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: whiteCardDecoration(Colors.white),
      child: TabBar(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: AppColors.ink,
          borderRadius: BorderRadius.circular(20),
        ),
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.muted,
        tabs: const [
          Tab(text: 'السائقين'),
          Tab(text: 'الأدمن'),
          Tab(text: 'الدعوات'),
        ],
      ),
    );
  }

  Widget buildUsersTab(UserRole role) {
    final isDriver = role == UserRole.driver;

    return BlocBuilder<RolesCubit, RolesState>(
      builder: (context, state) {
        if (state is RolesFailure) {
          return Center(child: Text(state.message));
        }
        if (state is! RolesSuccess) {
          return const Center(child: CircularProgressIndicator());
        }
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final user in state.users)
                    if (user.role == role)
                      buildUserCard(user.name, user.email, isDriver),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.read<InvitesCubit>().createInvite(role);
                    DefaultTabController.of(context).animateTo(2);
                  },
                  icon: const Icon(Icons.add),
                  label: Text(
                    isDriver ? 'دعوة سائق جديد' : 'دعوة أدمن جديد',
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget buildUserCard(String name, String email, bool isDriver) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: whiteCardDecoration(Colors.white),
      child: Row(
        children: [
          const IconBox(icon: Icons.person_outline, isActive: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  email,
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          buildBadge(isDriver ? 'سائق' : 'أدمن'),
        ],
      ),
    );
  }

  Widget buildBadge(String title) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.orangeSoft,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(title, style: const TextStyle(fontSize: 12)),
    );
  }

  Widget buildInvitesTab() {
    return BlocConsumer<InvitesCubit, InvitesState>(
      listener: (context, state) {
        if (state is InvitesFailure) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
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
            NewCodeCard(onCreate: cubit.createInvite),
            const SizedBox(height: 16),
            const Text(
              'الأكواد',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            for (final invite in state.invites)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: whiteCardDecoration(Colors.white),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            invite.code,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          buildBadge(
                            '${invite.role == UserRole.admin ? 'أدمن' : 'سائق'} · '
                            '${invite.used ? 'استُخدم' : 'غير مستخدم'}',
                          ),
                        ],
                      ),
                    ),
                    if (!invite.used) ...[
                      IconButton(
                        icon: const Icon(Icons.copy),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: invite.code));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('تم نسخ الكود')),
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.chat_bubble,
                          color: AppColors.orange,
                        ),
                        onPressed: () => cubit.shareInvite(invite.code),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class NewCodeCard extends StatefulWidget {
  const NewCodeCard({super.key, required this.onCreate});

  final void Function(UserRole role) onCreate;

  @override
  State<NewCodeCard> createState() => _NewCodeCardState();
}

class _NewCodeCardState extends State<NewCodeCard> {
  UserRole selectedRole = UserRole.driver;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: whiteCardDecoration(Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('كود جديد', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              buildChoice('سائق', UserRole.driver),
              const SizedBox(width: 8),
              buildChoice('أدمن', UserRole.admin),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => widget.onCreate(selectedRole),
              icon: const Icon(Icons.key),
              label: const Text('إنشاء كود دعوة'),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildChoice(String title, UserRole role) {
    return ChoiceChip(
      label: Text(title),
      selected: selectedRole == role,
      onSelected: (_) {
        setState(() {
          selectedRole = role;
        });
      },
    );
  }
}