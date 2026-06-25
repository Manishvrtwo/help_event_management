import '../../../core/models/user_model.dart';

abstract class AdminState {}

class AdminInitial extends AdminState {}

class AdminLoading extends AdminState {}

class OrganizerRegistered extends AdminState {
  final UserModel organizer;
  OrganizerRegistered(this.organizer);
}

class AdminError extends AdminState {
  final String message;
  AdminError(this.message);
}
