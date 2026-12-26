import 'dart:async';

import 'package:waslha/features/admin/data/invite_model.dart';
import 'package:waslha/features/admin/repository/admin_repository.dart';
import 'package:waslha/features/auth/data/app_user.dart';

class AdminRepositoryImpl implements AdminRepository {
  final List<AppUser> _users = [
    AppUser(
      id: 'd1',
      name: 'أحمد الشامي',
      email: 'ahmad@example.com',
      role: UserRole.driver,
      warehouseId: 'w1',
    ),
    AppUser(
      id: 'd2',
      name: 'خالد الحلبي',
      email: 'khaled@example.com',
      role: UserRole.driver,
      warehouseId: 'w3',
    ),
    AppUser(
      id: 'a1',
      name: 'مها',
      email: 'maha@example.com',
      role: UserRole.admin,
    ),
  ];

  final List<Invite> _invites = [
    Invite(code: 'DRV-7H2K9Q', role: UserRole.driver, used: false),
    Invite(code: 'ADM-4K8D2W', role: UserRole.admin, used: false),
    Invite(code: 'DRV-9QXP4M', role: UserRole.driver, used: true),
  ];

  final StreamController<List<AppUser>> _usersController =
      StreamController<List<AppUser>>.broadcast();

  final StreamController<List<Invite>> _invitesController =
      StreamController<List<Invite>>.broadcast();

  @override
  Stream<List<AppUser>> watchUsers() async* {
    yield List<AppUser>.of(_users);
    yield* _usersController.stream;
  }

  @override
  Stream<List<Invite>> watchInvites() async* {
    yield List<Invite>.of(_invites);
    yield* _invitesController.stream;
  }

  @override
  Future<void> changeUserRole(String userId, UserRole role) async {
    final index = _users.indexWhere((user) => user.id == userId);
    if (index == -1) {
      throw Exception('User not found');
    }
    final old = _users[index];
    _users[index] = AppUser(
      id: old.id,
      name: old.name,
      email: old.email,
      role: role,
      warehouseId: old.warehouseId,
    );
    _usersController.add(List<AppUser>.of(_users));
  }

  @override
  Future<void> assignDriver(String orderId, String driverId) async {
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Future<Invite> createInvite(UserRole role) async {
    final prefix = role == UserRole.admin ? 'ADM' : 'DRV';
    final invite = Invite(
      code: '$prefix-${_invites.length + 1000}',
      role: role,
      used: false,
    );
    _invites.add(invite);
    _invitesController.add(List<Invite>.of(_invites));
    return invite;
  }
}
