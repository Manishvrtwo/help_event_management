import '../../../core/models/booking_model.dart';

abstract class CheckinState {}

class CheckinInitial extends CheckinState {}

class CheckinScanning extends CheckinState {}

class CheckinSuccess extends CheckinState {
  final BookingModel booking;
  CheckinSuccess(this.booking);
}

class CheckinAlreadyDone extends CheckinState {
  final BookingModel booking;
  CheckinAlreadyDone(this.booking);
}

class CheckinError extends CheckinState {
  final String message;
  CheckinError(this.message);
}
