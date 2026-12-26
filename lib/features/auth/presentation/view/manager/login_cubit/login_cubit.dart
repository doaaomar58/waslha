import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/auth/presentation/view/manager/login_cubit/login_state.dart';
import 'package:waslha/features/auth/repository/auth_repository.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthRepository _authRepository;

  LoginCubit(this._authRepository) : super(const LoginInitial());

  Future<void> signInWithGoogle() async {
  emit(const LoginLoading());
  try {
    final user = await _authRepository.signInWithGoogle();
    if (user == null) {
      emit(const LoginFailure('تم إلغاء تسجيل الدخول أو حدث خطأ'));
      return;
    }
    emit(LoginSuccess(user));
  } catch (e) {
    emit(LoginFailure(e.toString()));
  }
}
}
