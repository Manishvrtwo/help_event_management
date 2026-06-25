import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';
import '../../../core/models/event_model.dart';
import '../../../core/models/ticket_type_model.dart';
import '../../../core/services/firestore_service.dart';
import 'booking_state.dart';

class BookingCubit extends Cubit<BookingState> {
  final FirestoreService _firestore;

  BookingCubit(this._firestore) : super(BookingInitial());

  void loadBrowseEvents() {
    emit(BookingLoading());
    _firestore.streamActiveEvents().listen(
      (events) => emit(BrowseEventsLoaded(events)),
      onError: (e) => emit(BookingError(e.toString())),
    );
  }

  Future<void> loadSeatSelection(String eventId) async {
    emit(BookingLoading());
    try {
      final event = await _firestore.getEvent(eventId);
      final ticketTypes = await _firestore.getTicketTypes(eventId);
      final bookedSeats = await _firestore.getBookedSeatsForEvent(eventId);
      emit(SeatSelectionReady(event, ticketTypes, bookedSeats));
    } catch (e) {
      emit(BookingError('Failed to load seat data.'));
    }
  }

  void prepareSummary({
    required EventModel event,
    required TicketTypeModel ticketType,
    required List<String> seats,
  }) {
    emit(BookingSummaryReady(
      event: event,
      ticketType: ticketType,
      selectedSeats: seats,
      discountInCents: 0,
    ));
  }

  Future<void> applyPromoCode(
    String code,
    TicketTypeModel ticketType,
    EventModel event,
    List<String> seats,
  ) async {
    if (!ticketType.isPromoValid || ticketType.promoCode != code.trim()) {
      emit(PromoError('Invalid or expired promo code.'));
      emit(BookingSummaryReady(
        event: event,
        ticketType: ticketType,
        selectedSeats: seats,
        discountInCents: 0,
      ));
      return;
    }
    final discountPerSeat =
        (ticketType.priceInCents * (ticketType.discountPercent ?? 0)) ~/ 100;
    final totalDiscount = discountPerSeat * seats.length;
    emit(PromoApplied(totalDiscount, code));
    emit(BookingSummaryReady(
      event: event,
      ticketType: ticketType,
      selectedSeats: seats,
      discountInCents: totalDiscount,
      appliedPromoCode: code,
    ));
  }

  Future<String> createBooking({
    required String eventId,
    required String attendeeId,
    required String ticketTypeId,
    required List<String> seats,
    required int totalAmountInCents,
    required int discountInCents,
  }) async {
    emit(BookingLoading());
    try {
      final qrData =
          '${const Uuid().v4()}_${attendeeId}_$eventId';
      final bookingId = await _firestore.createBookingWithTransaction(
        eventId: eventId,
        attendeeId: attendeeId,
        ticketTypeId: ticketTypeId,
        seats: seats,
        totalAmountInCents: totalAmountInCents,
        discountInCents: discountInCents,
        qrCodeData: qrData,
      );
      emit(BookingCreated(bookingId, totalAmountInCents));
      return bookingId;
    } catch (e) {
      emit(BookingError(
          e.toString().contains('Not enough seats')
              ? 'Selected seats are no longer available.'
              : 'Booking failed. Please try again.'));
      rethrow;
    }
  }

  void loadMyBookings(String attendeeId) {
    emit(BookingLoading());
    _firestore.streamMyBookings(attendeeId).listen(
      (bookings) => emit(MyBookingsLoaded(bookings)),
      onError: (e) => emit(BookingError(e.toString())),
    );
  }

  Future<void> cancelBooking(
      String bookingId, String ticketTypeId, int seatCount) async {
    emit(BookingLoading());
    try {
      await _firestore.cancelBookingWithTransaction(
          bookingId, ticketTypeId, seatCount);
      emit(BookingCancelled());
    } catch (e) {
      emit(BookingError('Failed to cancel booking.'));
    }
  }
}
