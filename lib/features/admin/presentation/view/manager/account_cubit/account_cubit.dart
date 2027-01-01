import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/admin/presentation/view/manager/account_cubit/account_state.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';

class AccountCubit extends Cubit<AccountState> {
  final AuthRepository _repository;

  AccountCubit(this._repository) : super(AccountLoading());

  Future<void> load() async {
    try {
      emit(AccountSuccess(await _repository.currentUser()));
    } catch (e) {
      emit(AccountFailure(e.toString()));
    }
  }

  Future<void> signOut() async {
    try {
      await _repository.signOut();
      emit(AccountSignedOut());
    } catch (e) {
      emit(AccountFailure(e.toString()));
    }
  }
}