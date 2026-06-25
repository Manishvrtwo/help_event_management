import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import '../models/ticket_type_model.dart';
import '../models/booking_model.dart';
import '../models/waitlist_model.dart';
import '../models/payment_model.dart';
import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── Users ────────────────────────────────────────────────────────────────
  Future<UserModel> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return UserModel.fromFirestore(doc);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) =>
      _db.collection('users').doc(uid).update(data);

  // ── Events ───────────────────────────────────────────────────────────────
  Stream<List<EventModel>> streamActiveEvents() => _db
      .collection('events')
      .where('status', isEqualTo: 'active')
      .orderBy('date')
      .snapshots()
      .map((s) => s.docs.map(EventModel.fromFirestore).toList());

  Stream<List<EventModel>> streamOrganizerEvents(String organizerId) => _db
      .collection('events')
      .where('organizerId', isEqualTo: organizerId)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(EventModel.fromFirestore).toList());

  Future<EventModel> getEvent(String eventId) async {
    final doc = await _db.collection('events').doc(eventId).get();
    return EventModel.fromFirestore(doc);
  }

  Future<String> createEvent(Map<String, dynamic> data) async {
    final ref = await _db.collection('events').add(data);
    return ref.id;
  }

  Future<void> updateEvent(String eventId, Map<String, dynamic> data) =>
      _db.collection('events').doc(eventId).update(data);

  Future<void> deleteEvent(String eventId) =>
      _db.collection('events').doc(eventId).delete();

  Future<List<DateTime>> getBookedEventDates() async {
    final snap = await _db.collection('events').get();
    return snap.docs.map((d) {
      final data = d.data();
      final ts = data['date'] as Timestamp?;
      return ts?.toDate() ?? DateTime.now();
    }).toList();
  }

  // ── Ticket Types ─────────────────────────────────────────────────────────
  Stream<List<TicketTypeModel>> streamTicketTypes(String eventId) => _db
      .collection('ticketTypes')
      .where('eventId', isEqualTo: eventId)
      .snapshots()
      .map((s) => s.docs.map(TicketTypeModel.fromFirestore).toList());

  Future<List<TicketTypeModel>> getTicketTypes(String eventId) async {
    final snap = await _db
        .collection('ticketTypes')
        .where('eventId', isEqualTo: eventId)
        .get();
    return snap.docs.map(TicketTypeModel.fromFirestore).toList();
  }

  Future<String> createTicketType(Map<String, dynamic> data) async {
    final ref = await _db.collection('ticketTypes').add(data);
    return ref.id;
  }

  Future<void> updateTicketType(String id, Map<String, dynamic> data) =>
      _db.collection('ticketTypes').doc(id).update(data);

  Future<void> deleteTicketType(String id) =>
      _db.collection('ticketTypes').doc(id).delete();

  // ── Bookings ─────────────────────────────────────────────────────────────
  Stream<List<BookingModel>> streamMyBookings(String attendeeId) => _db
      .collection('bookings')
      .where('attendeeId', isEqualTo: attendeeId)
      .orderBy('bookedAt', descending: true)
      .snapshots()
      .map((s) => s.docs.map(BookingModel.fromFirestore).toList());

  Stream<List<BookingModel>> streamEventBookings(String eventId) => _db
      .collection('bookings')
      .where('eventId', isEqualTo: eventId)
      .snapshots()
      .map((s) => s.docs.map(BookingModel.fromFirestore).toList());

  Future<BookingModel> getBooking(String bookingId) async {
    final doc = await _db.collection('bookings').doc(bookingId).get();
    return BookingModel.fromFirestore(doc);
  }

  Future<String> createBookingWithTransaction({
    required String eventId,
    required String attendeeId,
    required String ticketTypeId,
    required List<String> seats,
    required int totalAmountInCents,
    required int discountInCents,
    required String qrCodeData,
  }) async {
    final ticketTypeRef = _db.collection('ticketTypes').doc(ticketTypeId);
    final bookingRef = _db.collection('bookings').doc();

    await _db.runTransaction((tx) async {
      final ticketSnap = await tx.get(ticketTypeRef);
      final available = (ticketSnap.data()?['availableSeats'] ?? 0) as int;
      if (available < seats.length) throw Exception('Not enough seats available');

      tx.update(ticketTypeRef, {'availableSeats': available - seats.length});
      tx.set(bookingRef, {
        'eventId': eventId,
        'attendeeId': attendeeId,
        'ticketTypeId': ticketTypeId,
        'seats': seats,
        'quantity': seats.length,
        'totalAmount': totalAmountInCents / 100.0,
        'discountApplied': discountInCents / 100.0,
        'status': 'confirmed',
        'qrCodeData': qrCodeData,
        'bookedAt': FieldValue.serverTimestamp(),
      });
    });

    return bookingRef.id;
  }

  Future<void> cancelBookingWithTransaction(
      String bookingId, String ticketTypeId, int seatCount) async {
    final bookingRef = _db.collection('bookings').doc(bookingId);
    final ticketTypeRef = _db.collection('ticketTypes').doc(ticketTypeId);

    await _db.runTransaction((tx) async {
      final ticketSnap = await tx.get(ticketTypeRef);
      final available = (ticketSnap.data()?['availableSeats'] ?? 0) as int;
      tx.update(bookingRef, {'status': 'cancelled'});
      tx.update(ticketTypeRef, {'availableSeats': available + seatCount});
    });
  }

  Future<void> updateBookingStatus(String bookingId, String status) =>
      _db.collection('bookings').doc(bookingId).update({'status': status});

  Future<BookingModel?> getBookingByQr(String qrData) async {
    final parts = qrData.split('_');
    if (parts.isEmpty) return null;
    final bookingId = parts[0];
    final doc = await _db.collection('bookings').doc(bookingId).get();
    if (!doc.exists) return null;
    return BookingModel.fromFirestore(doc);
  }

  Future<List<String>> getBookedSeatsForEvent(String eventId) async {
    final snap = await _db
        .collection('bookings')
        .where('eventId', isEqualTo: eventId)
        .where('status', whereIn: ['confirmed', 'checked_in']).get();
    final seats = <String>[];
    for (final doc in snap.docs) {
      seats.addAll(List<String>.from(doc.data()['seats'] ?? []));
    }
    return seats;
  }

  // ── Payments ─────────────────────────────────────────────────────────────
  Future<String> createPayment(Map<String, dynamic> data) async {
    final ref = await _db.collection('payments').add(data);
    return ref.id;
  }

  Future<void> updatePayment(String paymentId, Map<String, dynamic> data) =>
      _db.collection('payments').doc(paymentId).update(data);

  // ── Waitlist ─────────────────────────────────────────────────────────────
  Future<String> joinWaitlist(Map<String, dynamic> data) async {
    final ref = await _db.collection('waitlist').add(data);
    return ref.id;
  }

  Future<void> leaveWaitlist(String waitlistId) =>
      _db.collection('waitlist').doc(waitlistId).delete();

  Future<WaitlistModel?> getMyWaitlistEntry(
      String eventId, String attendeeId) async {
    final snap = await _db
        .collection('waitlist')
        .where('eventId', isEqualTo: eventId)
        .where('attendeeId', isEqualTo: attendeeId)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return WaitlistModel.fromFirestore(snap.docs.first);
  }

  // ── Analytics ────────────────────────────────────────────────────────────
  Future<List<BookingModel>> getConfirmedBookingsForEvent(String eventId) async {
    final snap = await _db
        .collection('bookings')
        .where('eventId', isEqualTo: eventId)
        .where('status', whereIn: ['confirmed', 'checked_in']).get();
    return snap.docs.map(BookingModel.fromFirestore).toList();
  }

  Future<List<BookingModel>> getAllConfirmedBookings() async {
    final snap = await _db
        .collection('bookings')
        .where('status', whereIn: ['confirmed', 'checked_in']).get();
    return snap.docs.map(BookingModel.fromFirestore).toList();
  }

  Future<List<EventModel>> getAllEvents() async {
    final snap = await _db.collection('events').get();
    return snap.docs.map(EventModel.fromFirestore).toList();
  }

  Future<PaymentModel?> getPaymentForBooking(String bookingId) async {
    final snap = await _db
        .collection('payments')
        .where('bookingId', isEqualTo: bookingId)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return PaymentModel.fromFirestore(snap.docs.first);
  }
}
