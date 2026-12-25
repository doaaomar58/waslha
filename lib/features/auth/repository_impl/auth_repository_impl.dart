import 'package:wasleh/features/auth/data/app_user.dart';
import 'package:wasleh/features/auth/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AppUser? _currentUser;

  @override
  Future<AppUser?> signInWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1));
    _currentUser = const AppUser(
      id: 'u1',
      name: 'ليلى',
      email: 'layla@example.com',
      role: UserRole.customer,
    );
    return _currentUser;
  }

  @override
  Future<AppUser?> currentUser() async {
    return _currentUser;
  }

  @override
  Future<void> signOut() async {
    _currentUser = null;
  }

  @override
  Future<UserRole?> checkInviteCode(String code) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (code == 'DRV-7H2K9Q') {
      return UserRole.driver;
    }
    if (code == 'ADM-4K8D2W') {
      return UserRole.admin;
    }
    return null;
  }
}
