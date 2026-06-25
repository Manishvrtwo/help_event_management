import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String id;
  final String bookingId;
  final int amountInCents;
  final String method;
  final String status;
  final DateTime? paidAt;

  const PaymentModel({
    required this.id,
    required this.bookingId,
    required this.amountInCents,
    required this.method,
    required this.status,
    this.paidAt,
  });

  double get amountInRinggit => amountInCents / 100.0;

  factory PaymentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PaymentModel(
      id: doc.id,
      bookingId: data['bookingId'] ?? '',
      amountInCents: (data['amount'] is double)
          ? (data['amount'] * 100).round()
          : ((data['amount'] ?? 0) as num).toInt(),
      method: data['method'] ?? 'credit_card',
      status: data['status'] ?? 'pending',
      paidAt: (data['paidAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() => {
        'bookingId': bookingId,
        'amount': amountInCents / 100.0,
        'method': method,
        'status': status,
        if (paidAt != null) 'paidAt': Timestamp.fromDate(paidAt!),
      };
}
