import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:waslha/features/admin/data/invite_model.dart';
import 'package:waslha/features/admin/repository/admin_repository.dart';
import 'package:waslha/features/auth/data/app_user.dart';

class AdminRepositoryImpl implements AdminRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  Stream<List<AppUser>> watchUsers() {
    return _firestore.collection('users').snapshots().map((snapshot) {
      return [
        for (final document in snapshot.docs)
          AppUser(
            id: document.id,
            name: document.data()['name'] as String,
            email: document.data()['email'] as String,
            role: UserRole.values.byName(document.data()['role'] as String),
          ),
      ];
    });
  }

  @override
  Stream<List<Invite>> watchInvites() {
    return _firestore.collection('invites').snapshots().map((snapshot) {
      return [
        for (final document in snapshot.docs)
          Invite(
            code: document.id,
            role: UserRole.values.byName(document.data()['role'] as String),
            used: document.data()['used'] as bool,
          ),
      ];
    });
  }

  @override
  Future<void> changeUserRole(String userId, UserRole role) async {
    await _firestore.collection('users').doc(userId).update({
      'role': role.name,
    });
  }

  @override
  Future<void> assignDriver(String orderId, String driverId) async {
    await _firestore.collection('orders').doc(orderId).update({
      'driverId': driverId,
    });
  }
  @override
  Future<Invite> createInvite(UserRole role) async {
    const characters = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final random = Random.secure();
    final suffix = List.generate(
      6,
      (index) => characters[random.nextInt(characters.length)],
    ).join();
    final prefix = role == UserRole.admin ? 'ADM' : 'DRV';
    final code = '$prefix-$suffix';

    await _firestore.collection('invites').doc(code).set({
      'role': role.name,
      'used': false,
    });

    return Invite(code: code, role: role, used: false);
  }
  @override
  Stream<List<AppUser>> watchDrivers() {
    return watchUsers().map(
          (users) => users.where((user) => user.role == UserRole.driver).toList(),
    );
  }

  @override
  Future<void> assignOrders(List<String> orderIds, String driverId) async {
    if (orderIds.isEmpty) {
      throw Exception('اختاري طلباً واحداً على الأقل');
    }
    for (final orderId in orderIds) {
      await assignDriver(orderId, driverId);
    }
  }
}