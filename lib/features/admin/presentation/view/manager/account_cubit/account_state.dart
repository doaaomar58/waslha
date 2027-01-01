import 'package:waslha/features/auth/data/app_user.dart';

sealed class AccountState {}

final class AccountLoading extends AccountState {}

final class AccountSuccess extends AccountState {
  final AppUser? user;
  AccountSuccess(this.user);
}

final class AccountSignedOut extends AccountState {}

final class AccountFailure extends AccountState {
  final String message;
  AccountFailure(this.message);
}