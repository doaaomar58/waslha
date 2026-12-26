import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/auth/presentation/view/manager/invite_cubit/invite_state.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';

class InviteCubit extends Cubit<InviteState> {
  final AuthRepository _authRepository;

  InviteCubit(this._authRepository) : super(const InviteInitial());

  Future<void> checkCode(String code) async {
  emit(const InviteLoading());
  try {
    final role = await _authRepository.checkInviteCode(code);
    if (role == null) {
      emit(const InviteFailure('كود الدعوة غير صحيح'));
      return;
    }
    emit(InviteSuccess(role));
  } catch (e) {
    emit(InviteFailure(e.toString()));
  }
}
}
