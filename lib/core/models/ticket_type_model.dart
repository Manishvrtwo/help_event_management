import 'package:cloud_firestore/cloud_firestore.dart';

class TicketTypeModel {
  final String id;
  final String eventId;
  final String category;
  final int priceInCents;
  final int totalSeats;
  final int availableSeats;
  final String section;
  final String? promoCode;
  final int? discountPercent;
  final DateTime? promoExpiry;

  const TicketTypeModel({
    required this.id,
    required this.eventId,
    required this.category,
    required this.priceInCents,
    required this.totalSeats,
    required this.availableSeats,
    required this.section,
    this.promoCode,
    this.discountPercent,
    this.promoExpiry,
  });

  double get priceInRinggit => priceInCents / 100.0;
  bool get isSoldOut => availableSeats <= 0;

  bool get isPromoValid {
    if (promoCode == null || promoExpiry == null) return false;
    return DateTime.now().isBefore(promoExpiry!);
  }

  factory TicketTypeModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TicketTypeModel(
      id: doc.id,
      eventId: data['eventId'] ?? '',
      category: data['category'] ?? 'general',
      priceInCents: (data['price'] is double)
          ? (data['price'] * 100).round()
          : ((data['price'] ?? 0) as num).toInt(),
      totalSeats: (data['totalSeats'] ?? 0) as int,
      availableSeats: (data['availableSeats'] ?? 0) as int,
      section: data['section'] ?? 'lower_foyer',
      promoCode: data['promoCode'],
      discountPercent: data['discountPercent'] as int?,
      promoExpiry: (data['promoExpiry'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'eventId': eventId,
        'category': category,
        'price': priceInCents / 100.0,
        'totalSeats': totalSeats,
        'availableSeats': availableSeats,
        'section': section,
        if (promoCode != null) 'promoCode': promoCode,
        if (discountPercent != null) 'discountPercent': discountPercent,
        if (promoExpiry != null) 'promoExpiry': Timestamp.fromDate(promoExpiry!),
      };
}
