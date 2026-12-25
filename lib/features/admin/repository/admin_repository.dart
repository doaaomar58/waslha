import 'package:wasleh/features/admin/data/invite_model.dart';
import 'package:wasleh/features/auth/data/app_user.dart';

abstract class AdminRepository {
  Stream<List<AppUser>> watchUsers();

  Future<void> changeUserRole(String userId, UserRole role);

  Future<void> assignDriver(String orderId, String driverId);

  Stream<List<Invite>> watchInvites();

  Future<Invite> createInvite(UserRole role);
}
