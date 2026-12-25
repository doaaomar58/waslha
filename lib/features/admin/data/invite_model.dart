import 'package:wasleh/features/auth/data/app_user.dart';

class Invite {
  final String code;
  final UserRole role;
  final bool used;

  const Invite({
    required this.code,
    required this.role,
    required this.used,
  });
}
