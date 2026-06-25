import '../../../core/models/waitlist_model.dart';

abstract class WaitlistState {}

class WaitlistInitial extends WaitlistState {}

class WaitlistLoading extends WaitlistState {}

class WaitlistJoined extends WaitlistState {
  final WaitlistModel entry;
  WaitlistJoined(this.entry);
}

class WaitlistLeft extends WaitlistState {}

class WaitlistStatusLoaded extends WaitlistState {
  final WaitlistModel? myEntry;
  WaitlistStatusLoaded(this.myEntry);
}

class WaitlistError extends WaitlistState {
  final String message;
  WaitlistError(this.message);
}
