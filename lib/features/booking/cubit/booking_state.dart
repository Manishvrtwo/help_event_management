import '../../../core/models/booking_model.dart';
import '../../../core/models/event_model.dart';
import '../../../core/models/ticket_type_model.dart';

abstract class BookingState {}

class BookingInitial extends BookingState {}

class BookingLoading extends BookingState {}

class BrowseEventsLoaded extends BookingState {
  final List<EventModel> events;
  BrowseEventsLoaded(this.events);
}

class SeatSelectionReady extends BookingState {
  final EventModel event;
  final List<TicketTypeModel> ticketTypes;
  final List<String> bookedSeats;
  SeatSelectionReady(this.event, this.ticketTypes, this.bookedSeats);
}

class BookingSummaryReady extends BookingState {
  final EventModel event;
  final TicketTypeModel ticketType;
  final List<String> selectedSeats;
  final int discountInCents;
  final String? appliedPromoCode;
  BookingSummaryReady({
    required this.event,
    required this.ticketType,
    required this.selectedSeats,
    required this.discountInCents,
    this.appliedPromoCode,
  });
  int get subtotalInCents => ticketType.priceInCents * selectedSeats.length;
  int get totalInCents => subtotalInCents - discountInCents;
}

class MyBookingsLoaded extends BookingState {
  final List<BookingModel> bookings;
  MyBookingsLoaded(this.bookings);
}

class BookingCreated extends BookingState {
  final String bookingId;
  final int totalAmountInCents;
  BookingCreated(this.bookingId, this.totalAmountInCents);
}

class BookingCancelled extends BookingState {}

class PromoApplied extends BookingState {
  final int discountInCents;
  final String promoCode;
  PromoApplied(this.discountInCents, this.promoCode);
}

class PromoError extends BookingState {
  final String message;
  PromoError(this.message);
}

class BookingError extends BookingState {
  final String message;
  BookingError(this.message);
}
