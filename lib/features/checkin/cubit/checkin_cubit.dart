import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/firestore_service.dart';
import 'checkin_state.dart';

class CheckinCubit extends Cubit<CheckinState> {
  final FirestoreService _firestore;

  CheckinCubit(this._firestore) : super(CheckinInitial());

  Future<void> validateEntry(String qrData) async {
    emit(CheckinScanning());
    try {
      final booking = await _firestore.getBookingByQr(qrData);
      if (booking == null) {
        emit(CheckinError('Ticket not found. Invalid QR code.'));
        return;
      }
      if (booking.isCheckedIn) {
        emit(CheckinAlreadyDone(booking));
        return;
      }
      if (booking.isCancelled) {
        emit(CheckinError('This booking has been cancelled.'));
        return;
      }
      await _firestore.updateBookingStatus(booking.id, 'checked_in');
      emit(CheckinSuccess(booking.copyWith(status: 'checked_in')));
    } catch (e) {
      emit(CheckinError('Failed to validate ticket. Please try again.'));
    }
  }

  void reset() => emit(CheckinInitial());
}
