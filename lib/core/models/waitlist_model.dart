import 'package:cloud_firestore/cloud_firestore.dart';

class WaitlistModel {
  final String id;
  final String eventId;
  final String attendeeId;
  final String email;
  final String phone;
  final DateTime joinedAt;
  final String status;

  const WaitlistModel({
    required this.id,
    required this.eventId,
    required this.attendeeId,
    required this.email,
    required this.phone,
    required this.joinedAt,
    required this.status,
  });

  factory WaitlistModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return WaitlistModel(
      id: doc.id,
      eventId: data['eventId'] ?? '',
      attendeeId: data['attendeeId'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      joinedAt: (data['joinedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'waiting',
    );
  }

  Map<String, dynamic> toMap() => {
        'eventId': eventId,
        'attendeeId': attendeeId,
        'email': email,
        'phone': phone,
        'joinedAt': Timestamp.fromDate(joinedAt),
        'status': status,
      };
}
