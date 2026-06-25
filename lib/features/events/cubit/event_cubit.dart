import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/models/ticket_type_model.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/services/storage_service.dart';
import 'event_state.dart';

class EventCubit extends Cubit<EventState> {
  final FirestoreService _firestore;
  final StorageService _storage;

  EventCubit(this._firestore, this._storage) : super(EventInitial());

  Future<void> loadOrganizerEvents(String organizerId) async {
    emit(EventLoading());
    try {
      _firestore.streamOrganizerEvents(organizerId).listen(
        (events) => emit(EventsLoaded(events)),
        onError: (e) => emit(EventError(e.toString())),
      );
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  Future<void> loadEventDetail(String eventId) async {
    emit(EventLoading());
    try {
      final event = await _firestore.getEvent(eventId);
      final ticketTypes = await _firestore.getTicketTypes(eventId);
      emit(EventDetailLoaded(event, ticketTypes));
    } catch (e) {
      emit(EventError(e.toString()));
    }
  }

  Future<void> createEvent({
    required String title,
    required String description,
    required DateTime date,
    required String time,
    required String organizerId,
    File? posterFile,
  }) async {
    emit(EventLoading());
    try {
      final data = {
        'title': title,
        'description': description,
        'date': Timestamp.fromDate(date),
        'time': time,
        'organizerId': organizerId,
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      };
      final eventId = await _firestore.createEvent(data);
      if (posterFile != null) {
        final url = await _storage.uploadEventPoster(posterFile, eventId);
        await _firestore.updateEvent(eventId, {'posterUrl': url});
      }
      emit(EventCreated(eventId));
    } catch (e) {
      emit(EventError('Failed to create event. Please try again.'));
    }
  }

  Future<void> updateEvent(
      String eventId, Map<String, dynamic> data, File? posterFile) async {
    emit(EventLoading());
    try {
      if (posterFile != null) {
        final url = await _storage.uploadEventPoster(posterFile, eventId);
        data['posterUrl'] = url;
      }
      await _firestore.updateEvent(eventId, data);
      emit(EventUpdated());
    } catch (e) {
      emit(EventError('Failed to update event.'));
    }
  }

  Future<void> deleteEvent(String eventId) async {
    emit(EventLoading());
    try {
      await _firestore.deleteEvent(eventId);
      await _storage.deleteEventPoster(eventId);
      emit(EventDeleted());
    } catch (e) {
      emit(EventError('Failed to delete event.'));
    }
  }

  Future<void> saveTicketType({
    required String? existingId,
    required String eventId,
    required String category,
    required int priceInCents,
    required int totalSeats,
    required String section,
    String? promoCode,
    int? discountPercent,
    DateTime? promoExpiry,
  }) async {
    emit(EventLoading());
    try {
      final model = TicketTypeModel(
        id: existingId ?? '',
        eventId: eventId,
        category: category,
        priceInCents: priceInCents,
        totalSeats: totalSeats,
        availableSeats: totalSeats,
        section: section,
        promoCode: promoCode,
        discountPercent: discountPercent,
        promoExpiry: promoExpiry,
      );
      if (existingId == null) {
        await _firestore.createTicketType(model.toMap());
      } else {
        await _firestore.updateTicketType(existingId, model.toMap());
      }
      emit(TicketTypeSaved());
    } catch (e) {
      emit(EventError('Failed to save ticket type.'));
    }
  }

  Future<List<DateTime>> getBlockedDates() async {
    try {
      return await _firestore.getBookedEventDates();
    } catch (_) {
      return [];
    }
  }
}
