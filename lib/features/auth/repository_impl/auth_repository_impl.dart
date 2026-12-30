import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:waslha/features/auth/data/app_user.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final firebase_auth.FirebaseAuth _firebaseAuth =
      firebase_auth.FirebaseAuth.instance;

  @override
  String get currentUserId =>
      firebase_auth.FirebaseAuth.instance.currentUser!.uid;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  String get currentUserName =>
      firebase_auth.FirebaseAuth.instance.currentUser?.displayName ?? '';
      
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
    if (code.isEmpty) {
      return null;
    }

    final user = await currentUser() ?? await signInWithGoogle();
    if (user == null) {
      return null;
    }

    final invite = _firestore.collection('invites').doc(code);
    final data = (await invite.get()).data();
    if (data == null || data['used'] == true) {
      return null;
    }

    final role = UserRole.values.byName(data['role'] as String);
    final batch = _firestore.batch();
    batch.update(_firestore.collection('users').doc(user.id), {
      'role': role.name,
      'inviteCode': code,
    });
    batch.update(invite, {'used': true, 'usedBy': user.id});
    await batch.commit();

    return role;
  }
}
