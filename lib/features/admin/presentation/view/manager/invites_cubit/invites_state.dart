import 'package:waslha/features/admin/data/invite_model.dart';

sealed class InvitesState {
  const InvitesState();
}

final class InvitesLoading extends InvitesState {
  const InvitesLoading();
}

final class InvitesSuccess extends InvitesState {
  final List<Invite> invites;
  const InvitesSuccess(this.invites);
}

final class InvitesFailure extends InvitesState {
  final String message;
  const InvitesFailure(this.message);
}