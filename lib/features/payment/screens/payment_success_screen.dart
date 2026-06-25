import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/models/event_model.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/app_button.dart';

class PaymentSuccessScreen extends StatelessWidget {
  final String bookingId;
  final String qrCodeData;
  final EventModel event;
  final List<String> seats;

  const PaymentSuccessScreen({
    super.key,
    required this.bookingId,
    required this.qrCodeData,
    required this.event,
    required this.seats,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Booking Confirmed'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle,
                  color: AppColors.success, size: 64),
            ),
            const SizedBox(height: 16),
            Text('Payment Successful!', style: AppTextStyles.heading2),
            const SizedBox(height: 4),
            Text('Your booking is confirmed', style: AppTextStyles.bodySecondary),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  QrImageView(
                    data: qrCodeData,
                    version: QrVersions.auto,
                    size: 200,
                    backgroundColor: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(event.title, style: AppTextStyles.heading3),
                  const SizedBox(height: 4),
                  Text(DateFormatter.formatDate(event.date),
                      style: AppTextStyles.bodySecondary),
                  const SizedBox(height: 4),
                  Text('Seats: ${seats.join(', ')}',
                      style: AppTextStyles.body),
                  const SizedBox(height: 8),
                  Text(
                    'Show this QR code at the entrance',
                    style: AppTextStyles.caption
                        .copyWith(color: AppColors.info),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'View My Bookings',
              onPressed: () => context.go('/bookings'),
            ),
            const SizedBox(height: 12),
            AppButton(
              label: 'Browse More Events',
              onPressed: () => context.go('/home'),
              variant: ButtonVariant.outlined,
            ),
          ],
        ),
      ),
    );
  }
}
