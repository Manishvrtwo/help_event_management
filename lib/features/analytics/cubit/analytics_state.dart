import '../../../core/models/booking_model.dart';
import '../../../core/models/event_model.dart';

abstract class AnalyticsState {}

class AnalyticsInitial extends AnalyticsState {}

class AnalyticsLoading extends AnalyticsState {}

class AnalyticsLoaded extends AnalyticsState {
  final List<EventModel> events;
  final List<BookingModel> bookings;
  final EventModel? selectedEvent;

  AnalyticsLoaded({
    required this.events,
    required this.bookings,
    this.selectedEvent,
  });

  int get totalTicketsSold => bookings.length;
  int get totalRevenueInCents =>
      bookings.fold(0, (sum, b) => sum + b.totalAmountInCents);

  Map<String, int> get categoryBreakdown {
    final map = <String, int>{};
    for (final b in bookings) {
      map[b.ticketTypeId] = (map[b.ticketTypeId] ?? 0) + b.quantity;
    }
    return map;
  }

  Map<DateTime, int> get dailySales {
    final map = <DateTime, int>{};
    for (final b in bookings) {
      final day =
          DateTime(b.bookedAt.year, b.bookedAt.month, b.bookedAt.day);
      map[day] = (map[day] ?? 0) + b.quantity;
    }
    return map;
  }
}

class AnalyticsError extends AnalyticsState {
  final String message;
  AnalyticsError(this.message);
}

class PdfExporting extends AnalyticsState {}

class PdfExported extends AnalyticsState {}
