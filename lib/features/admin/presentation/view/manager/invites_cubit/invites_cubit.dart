import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:waslha/core/utils/whatsapp_launcher.dart';
import 'package:waslha/features/admin/data/invite_model.dart';
import 'package:waslha/features/admin/presentation/view/manager/invites_cubit/invites_state.dart';
import 'package:waslha/features/admin/repository/admin_repository.dart';
import 'package:waslha/features/auth/data/app_user.dart';

class InvitesCubit extends Cubit<InvitesState> {
  final AdminRepository _adminRepository;
  late final StreamSubscription<List<Invite>> _subscription;

  InvitesCubit(this._adminRepository) : super(const InvitesLoading()) {
    _subscription = _adminRepository.watchInvites().listen(
      (invites) => emit(InvitesSuccess(invites)),
      onError: (error) => emit(const InvitesFailure('تعذر تحميل الأكواد')),
      
    );
  }

  Future<void> createInvite(UserRole role) async {
    try {
      await _adminRepository.createInvite(role);
    } catch (e) {
      emit(const InvitesFailure('تعذر إنشاء الكود'));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
   Future<void> shareInvite(String code) async {
    await WhatsappLauncher.open(
      phone: '',
      message: 'كود دعوتك لتطبيق وصّلها: $code',
    );
  }

}