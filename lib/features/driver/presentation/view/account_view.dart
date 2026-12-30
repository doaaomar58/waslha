import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:waslha/core/theme/app_theme.dart';
import 'package:waslha/features/auth/presentation/view/login_view.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';
import 'package:waslha/features/driver/presentation/view/manager/availability_cubit/availability_cubit.dart';

class AccountView extends StatelessWidget {
  final String name;
  final VoidCallback onCollection;

  const AccountView({super.key, required this.name, required this.onCollection});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.all(16),
      children: [
        CircleAvatar(
          radius: 44,
          backgroundColor: AppColors.orangeSoft,
          child: Icon(Icons.person, size: 48, color: AppColors.orange),
        ),
        SizedBox(height: 8),
        Text(name, textAlign: TextAlign.center, style: TextStyle(fontSize: 22)),
        Text('سائق', textAlign: TextAlign.center),
        SizedBox(height: 16),
        _item(Icons.list, 'سجل التوصيلات', onCollection),
        _item(Icons.wallet, 'التحصيل والتسليمات', onCollection),
        _item(Icons.help_outline, 'المساعدة', () {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('قريباً')));
        }),
        SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: () => _signOut(context),
          icon: Icon(Icons.logout),
          label: Text('تسجيل الخروج'),
        ),
      ],
    );
  }

  Widget _item(IconData icon, String title, VoidCallback onTap) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppColors.orange),
        title: Text(title),
        trailing: Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  Future<void> _signOut(BuildContext context) async {
    final navigator = Navigator.of(context);
    final isSignedOut = await context
        .read<AvailabilityCubit>()
        .signOut(context.read<AuthRepository>());
    if (isSignedOut) {
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => LoginView()),
            (_) => false,
      );
    }
  }
}