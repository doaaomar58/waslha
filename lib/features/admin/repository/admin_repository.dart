import 'package:waslha/features/admin/data/invite_model.dart';
import 'package:waslha/features/auth/data/app_user.dart';

abstract class AdminRepository {
  Stream<List<AppUser>> watchUsers();

  Future<void> changeUserRole(String userId, UserRole role);

  Future<void> assignDriver(String orderId, String driverId);

  Stream<List<Invite>> watchInvites();

  Future<Invite> createInvite(UserRole role);

  Stream<List<AppUser>> watchDrivers();

  Future<void> assignOrders(List<String> orderIds, String driverId);
}
