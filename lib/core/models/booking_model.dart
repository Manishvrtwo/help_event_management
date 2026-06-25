import 'package:cloud_firestore/cloud_firestore.dart';

class BookingModel {
  final String id;
  final String eventId;
  final String attendeeId;
  final String ticketTypeId;
  final List<String> seats;
  final int quantity;
  final int totalAmountInCents;
  final int discountAppliedInCents;
  final String status;
  final String qrCodeData;
  final DateTime bookedAt;

  const BookingModel({
    required this.id,
    required this.eventId,
    required this.attendeeId,
    required this.ticketTypeId,
    required this.seats,
    required this.quantity,
    required this.totalAmountInCents,
    required this.discountAppliedInCents,
    required this.status,
    required this.qrCodeData,
    required this.bookedAt,
  });

  double get totalAmountInRinggit => totalAmountInCents / 100.0;
  double get discountInRinggit => discountAppliedInCents / 100.0;
  bool get isConfirmed => status == 'confirmed';
  bool get isCancelled => status == 'cancelled';
  bool get isCheckedIn => status == 'checked_in';

  bool get canCancel {
    final eventDate = bookedAt.add(const Duration(days: 1));
    return DateTime.now().isBefore(eventDate.subtract(const Duration(days: 7)));
  }

  factory BookingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BookingModel(
      id: doc.id,
      eventId: data['eventId'] ?? '',
      attendeeId: data['attendeeId'] ?? '',
      ticketTypeId: data['ticketTypeId'] ?? '',
      seats: List<String>.from(data['seats'] ?? []),
      quantity: (data['quantity'] ?? 0) as int,
      totalAmountInCents: (data['totalAmount'] is double)
          ? (data['totalAmount'] * 100).round()
          : ((data['totalAmount'] ?? 0) as num).toInt(),
      discountAppliedInCents: (data['discountApplied'] is double)
          ? (data['discountApplied'] * 100).round()
          : ((data['discountApplied'] ?? 0) as num).toInt(),
      status: data['status'] ?? 'confirmed',
      qrCodeData: data['qrCodeData'] ?? '',
      bookedAt: (data['bookedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'eventId': eventId,
        'attendeeId': attendeeId,
        'ticketTypeId': ticketTypeId,
        'seats': seats,
        'quantity': quantity,
        'totalAmount': totalAmountInCents / 100.0,
        'discountApplied': discountAppliedInCents / 100.0,
        'status': status,
        'qrCodeData': qrCodeData,
        'bookedAt': Timestamp.fromDate(bookedAt),
      };

  BookingModel copyWith({String? status, String? qrCodeData}) => BookingModel(
        id: id,
        eventId: eventId,
        attendeeId: attendeeId,
        ticketTypeId: ticketTypeId,
        seats: seats,
        quantity: quantity,
        totalAmountInCents: totalAmountInCents,
        discountAppliedInCents: discountAppliedInCents,
        status: status ?? this.status,
        qrCodeData: qrCodeData ?? this.qrCodeData,
        bookedAt: bookedAt,
      );
}
