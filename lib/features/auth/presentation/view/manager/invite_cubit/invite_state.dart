import 'package:waslha/features/auth/data/app_user.dart';

sealed class InviteState {
  const InviteState();
}

final class InviteInitial extends InviteState {
  const InviteInitial();
}

final class InviteLoading extends InviteState {
  const InviteLoading();
}

final class InviteSuccess extends InviteState {
  final UserRole role;
  const InviteSuccess(this.role);
}

final class InviteFailure extends InviteState {
  final String message;
  const InviteFailure(this.message);
}
