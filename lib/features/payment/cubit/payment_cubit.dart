import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/services/firestore_service.dart';
import 'payment_state.dart';

class PaymentCubit extends Cubit<PaymentState> {
  final FirestoreService _firestore;

  PaymentCubit(this._firestore) : super(PaymentInitial());

  Future<void> processPayment({
    required String bookingId,
    required int amountInCents,
    required String method,
    required String attendeeId,
  }) async {
    emit(PaymentProcessing());
    try {
      final paymentId = await _firestore.createPayment({
        'bookingId': bookingId,
        'amount': amountInCents / 100.0,
        'method': method,
        'status': 'pending',
        'attendeeId': attendeeId,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Simulate payment processing (replace with real gateway later)
      await Future.delayed(const Duration(seconds: 2));

      await _firestore.updatePayment(paymentId, {
        'status': 'success',
        'paidAt': FieldValue.serverTimestamp(),
      });

      final booking = await _firestore.getBooking(bookingId);
      await _firestore.updateBookingStatus(bookingId, 'confirmed');

      emit(PaymentSuccess(bookingId, booking.qrCodeData));
    } catch (e) {
      emit(PaymentFailed('Payment failed. Please try again.'));
    }
  }
}
