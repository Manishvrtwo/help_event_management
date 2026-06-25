import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/models/event_model.dart';
import '../../../core/services/firestore_service.dart';
import 'analytics_state.dart';

class AnalyticsCubit extends Cubit<AnalyticsState> {
  final FirestoreService _firestore;
  final String role;

  AnalyticsCubit(this._firestore, {required this.role})
      : super(AnalyticsInitial());

  Future<void> loadAnalytics({String? organizerId}) async {
    emit(AnalyticsLoading());
    try {
      List<EventModel> events;
      if (role == 'admin') {
        events = await _firestore.getAllEvents();
      } else {
        events = [];
        if (organizerId != null) {
          final stream =
              _firestore.streamOrganizerEvents(organizerId);
          events = await stream.first;
        }
      }
      final bookings = role == 'admin'
          ? await _firestore.getAllConfirmedBookings()
          : events.isEmpty
              ? <BookingModel>[]
              : await _firestore
                  .getConfirmedBookingsForEvent(events.first.id);

      emit(AnalyticsLoaded(events: events, bookings: bookings));
    } catch (e) {
      emit(AnalyticsError('Failed to load analytics.'));
    }
  }

  Future<void> selectEvent(EventModel event) async {
    final current = state;
    if (current is! AnalyticsLoaded) return;
    emit(AnalyticsLoading());
    try {
      final bookings =
          await _firestore.getConfirmedBookingsForEvent(event.id);
      emit(AnalyticsLoaded(
        events: current.events,
        bookings: bookings,
        selectedEvent: event,
      ));
    } catch (e) {
      emit(AnalyticsError('Failed to load event analytics.'));
    }
  }
}
