import 'package:waslha/features/auth/data/app_user.dart';

abstract class AuthRepository {
    String get currentUserId;
    String get currentUserName;
  Future<AppUser?> signInWithGoogle();

  Future<AppUser?> currentUser();

  Future<void> signOut();

  Future<UserRole?> checkInviteCode(String code);
}
