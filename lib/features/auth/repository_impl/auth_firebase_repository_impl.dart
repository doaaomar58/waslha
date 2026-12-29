import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:waslha/features/auth/data/app_user.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';

class AuthFirebaseRepositoryImpl implements AuthRepository {
  final firebase_auth.FirebaseAuth _firebaseAuth =
      firebase_auth.FirebaseAuth.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<AppUser> _loadUser(firebase_auth.User user) async {
    final document = _firestore.collection('users').doc(user.uid);
    final snapshot = await document.get();
    final data = snapshot.data();
    var role = UserRole.customer;

    if (data == null) {
      await document.set({
        'name': user.displayName ?? '',
        'email': user.email ?? '',
        'role': role.name,
      });
    } else {
      role = UserRole.values.byName(data['role'] as String);
    }

    return AppUser(
      id: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
      role: role,
    );
  }

  @override
  Future<AppUser?> signInWithGoogle() async {
    try {
      final googleUser = await GoogleSignIn.instance.authenticate();

      final clientAuth = await googleUser.authorizationClient.authorizeScopes([
        'email',
        'profile',
      ]);

      final credential = firebase_auth.GoogleAuthProvider.credential(
        idToken: googleUser.authentication.idToken,
        accessToken: clientAuth.accessToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );
      final firebaseUser = userCredential.user;

      if (firebaseUser == null) {
        return null;
      }

      return await _loadUser(firebaseUser);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<AppUser?> currentUser() async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) {
      return null;
    }
    return _loadUser(firebaseUser);
  }

  @override
  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _firebaseAuth.signOut();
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
