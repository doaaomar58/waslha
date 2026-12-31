import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/admin/presentation/view/manager/account_cubit/account_cubit.dart';
import 'package:waslha/features/admin/presentation/view/manager/account_cubit/account_state.dart';
import 'package:waslha/features/auth/presentation/view/login_view.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';

class AdminAccountView extends StatelessWidget {
  AdminAccountView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
      AccountCubit(context.read<AuthRepository>())..load(),
      child: Scaffold(
        appBar: AppBar(title: Text('حسابي')),
        body: BlocConsumer<AccountCubit, AccountState>(
          listener: (context, state) {
            if (state is AccountSignedOut) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => LoginView()),
                    (_) => false,
              );
            }
            if (state is AccountFailure) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          buildWhen: (_, state) => state is AccountSuccess,
          builder: (context, state) {
            final user = state is AccountSuccess ? state.user : null;
            return ListView(
              padding: EdgeInsets.all(16),
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.orangeSoft,
                  child: Icon(Icons.person, size: 48, color: AppColors.orange),
                ),
                Text(
                  user?.name ?? '',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 22),
                ),
                Center(child: Chip(label: Text('أدمن'))),
                _item(Icons.group_outlined, 'الأدوار والدعوات'),
                _item(Icons.warehouse_outlined, 'المستودعات'),
                _item(Icons.help_outline, 'المساعدة'),
                SizedBox(height: 32),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ink,
                  ),
                  onPressed: context.read<AccountCubit>().signOut,
                  icon: Icon(Icons.logout),
                  label: Text('تسجيل الخروج'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _item(IconData icon, String title) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icon, color: AppColors.orange),
        title: Text(title),
        trailing: Icon(Icons.chevron_right),
      ),
    );
  }
}