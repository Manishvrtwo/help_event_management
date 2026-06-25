import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/models/booking_model.dart';
import '../../../core/services/firestore_service.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/app_loader.dart';
import '../../../shared/widgets/status_badge.dart';

class QrDisplayScreen extends StatefulWidget {
  final String bookingId;
  const QrDisplayScreen({super.key, required this.bookingId});

  @override
  State<QrDisplayScreen> createState() => _QrDisplayScreenState();
}

class _QrDisplayScreenState extends State<QrDisplayScreen> {
  BookingModel? _booking;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadBooking();
  }

  Future<void> _loadBooking() async {
    try {
      final booking = await context.read<FirestoreService>().getBooking(widget.bookingId);
      if (mounted) setState(() { _booking = booking; _loading = false; });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Ticket'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const AppLoader.inline()
          : _booking == null
              ? const Center(child: Text('Booking not found.'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.08),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('E-Ticket', style: AppTextStyles.heading3),
                                StatusBadge(status: _booking!.status),
                              ],
                            ),
                            const SizedBox(height: 20),
                            if (_booking!.qrCodeData.isNotEmpty)
                              QrImageView(
                                data: _booking!.qrCodeData,
                                version: QrVersions.auto,
                                size: 220,
                                backgroundColor: Colors.white,
                              )
                            else
                              const Icon(Icons.qr_code,
                                  size: 160, color: AppColors.border),
                            const SizedBox(height: 20),
                            const Divider(),
                            _InfoRow('Booking ID',
                                _booking!.id.substring(0, 8).toUpperCase()),
                            _InfoRow('Seats', _booking!.seats.join(', ')),
                            _InfoRow('Quantity',
                                '${_booking!.quantity} seat(s)'),
                            _InfoRow(
                                'Amount',
                                DateFormatter.formatCurrencyFromCents(
                                    _booking!.totalAmountInCents)),
                            _InfoRow('Booked On',
                                DateFormatter.formatDate(_booking!.bookedAt)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.info.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.info_outline,
                                color: AppColors.info, size: 18),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Present this QR code to the event staff at the entrance.',
                                style: TextStyle(
                                    color: AppColors.info, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
              width: 100,
              child: Text(label, style: AppTextStyles.bodySecondary)),
          Expanded(
              child: Text(value,
                  style: AppTextStyles.body, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
