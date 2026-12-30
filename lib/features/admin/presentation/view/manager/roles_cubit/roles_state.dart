import 'package:waslha/features/auth/data/app_user.dart';

sealed class RolesState {
  const RolesState();
}

final class RolesLoading extends RolesState {
  const RolesLoading();
}

final class RolesSuccess extends RolesState {
  final List<AppUser> users;
  const RolesSuccess(this.users);
}

final class RolesFailure extends RolesState {
  final String message;
  const RolesFailure(this.message);
}