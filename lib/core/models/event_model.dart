import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String time;
  final String organizerId;
  final String? posterUrl;
  final String status;
  final DateTime createdAt;

  const EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.organizerId,
    this.posterUrl,
    required this.status,
    required this.createdAt,
  });

  bool get isActive => status == 'active';
  bool get isCancelled => status == 'cancelled';
  bool get isCompleted => status == 'completed';

  factory EventModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return EventModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      time: data['time'] ?? '',
      organizerId: data['organizerId'] ?? '',
      posterUrl: data['posterUrl'],
      status: data['status'] ?? 'active',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'description': description,
        'date': Timestamp.fromDate(date),
        'time': time,
        'organizerId': organizerId,
        if (posterUrl != null) 'posterUrl': posterUrl,
        'status': status,
        'createdAt': Timestamp.fromDate(createdAt),
      };

  EventModel copyWith({
    String? title,
    String? description,
    DateTime? date,
    String? time,
    String? posterUrl,
    String? status,
  }) =>
      EventModel(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        date: date ?? this.date,
        time: time ?? this.time,
        organizerId: organizerId,
        posterUrl: posterUrl ?? this.posterUrl,
        status: status ?? this.status,
        createdAt: createdAt,
      );
}
