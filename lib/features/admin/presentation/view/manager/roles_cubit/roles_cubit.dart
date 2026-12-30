import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/features/admin/presentation/view/manager/roles_cubit/roles_state.dart';
import 'package:waslha/features/admin/repository/admin_repository.dart';
import 'package:waslha/features/auth/data/app_user.dart';

class RolesCubit extends Cubit<RolesState> {
  final AdminRepository _adminRepository;
  late final StreamSubscription<List<AppUser>> _subscription;

  RolesCubit(this._adminRepository) : super(const RolesLoading()) {
    _subscription = _adminRepository.watchUsers().listen(
      (users) => emit(RolesSuccess(users)),
      onError: (error) => emit(const RolesFailure('تعذر تحميل المستخدمين')),
    );
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}