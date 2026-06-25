import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/waitlist_model.dart';
import '../../../core/services/firestore_service.dart';
import 'waitlist_state.dart';

class WaitlistCubit extends Cubit<WaitlistState> {
  final FirestoreService _firestore;

  WaitlistCubit(this._firestore) : super(WaitlistInitial());

  Future<void> checkStatus(String eventId, String attendeeId) async {
    emit(WaitlistLoading());
    try {
      final entry =
          await _firestore.getMyWaitlistEntry(eventId, attendeeId);
      emit(WaitlistStatusLoaded(entry));
    } catch (e) {
      emit(WaitlistError('Failed to check waitlist status.'));
    }
  }

  Future<void> joinWaitlist({
    required String eventId,
    required String attendeeId,
    required String email,
    required String phone,
  }) async {
    emit(WaitlistLoading());
    try {
      final id = await _firestore.joinWaitlist({
        'eventId': eventId,
        'attendeeId': attendeeId,
        'email': email,
        'phone': phone,
        'joinedAt': FieldValue.serverTimestamp(),
        'status': 'waiting',
      });
      final entry = WaitlistModel(
        id: id,
        eventId: eventId,
        attendeeId: attendeeId,
        email: email,
        phone: phone,
        joinedAt: DateTime.now(),
        status: 'waiting',
      );
      emit(WaitlistJoined(entry));
    } catch (e) {
      emit(WaitlistError('Failed to join waitlist. Please try again.'));
    }
  }

  Future<void> leaveWaitlist(String waitlistId) async {
    emit(WaitlistLoading());
    try {
      await _firestore.leaveWaitlist(waitlistId);
      emit(WaitlistLeft());
    } catch (e) {
      emit(WaitlistError('Failed to leave waitlist.'));
    }
  }
}
