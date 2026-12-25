import 'package:wasleh/features/auth/data/app_user.dart';

abstract class AuthRepository {
  Future<AppUser?> signInWithGoogle();

  Future<AppUser?> currentUser();

  Future<void> signOut();

  Future<UserRole?> checkInviteCode(String code);
}
