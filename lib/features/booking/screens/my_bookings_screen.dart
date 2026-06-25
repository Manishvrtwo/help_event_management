import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/cubits/auth_cubit/auth_cubit.dart';
import '../../../shared/cubits/auth_cubit/auth_state.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_loader.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/status_badge.dart';
import '../cubit/booking_cubit.dart';
import '../cubit/booking_state.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      context.read<BookingCubit>().loadMyBookings(authState.user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Bookings'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<BookingCubit, BookingState>(
        listener: (context, state) {
          if (state is BookingCancelled) {
            AppSnackbar.success(context, 'Booking cancelled successfully.');
            final authState = context.read<AuthCubit>().state;
            if (authState is AuthAuthenticated) {
              context.read<BookingCubit>().loadMyBookings(authState.user.uid);
            }
          } else if (state is BookingError) {
            AppSnackbar.error(context, state.message);
          }
        },
        builder: (context, state) {
          if (state is BookingLoading) return const AppLoader.inline();
          if (state is MyBookingsLoaded) {
            if (state.bookings.isEmpty) {
              return const AppEmptyState(
                message: 'No bookings yet. Browse events to get started!',
                icon: Icons.confirmation_number_outlined,
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.bookings.length,
              itemBuilder: (_, i) {
                final b = state.bookings[i];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Booking #${b.id.substring(0, 8).toUpperCase()}',
                                style: AppTextStyles.heading3,
                              ),
                            ),
                            StatusBadge(status: b.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Seats: ${b.seats.join(', ')}',
                            style: AppTextStyles.body),
                        Text('Qty: ${b.quantity}',
                            style: AppTextStyles.bodySecondary),
                        Text(
                            'Total: ${DateFormatter.formatCurrencyFromCents(b.totalAmountInCents)}',
                            style: AppTextStyles.body
                                .copyWith(color: AppColors.primary)),
                        Text(
                            'Booked: ${DateFormatter.formatDate(b.bookedAt)}',
                            style: AppTextStyles.caption),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            if (b.isConfirmed || b.isCheckedIn)
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      context.push('/bookings/${b.id}/qr'),
                                  icon: const Icon(Icons.qr_code, size: 16),
                                  label: const Text('View QR'),
                                  style: OutlinedButton.styleFrom(
                                      foregroundColor: AppColors.primary),
                                ),
                              ),
                            if (b.isConfirmed && b.canCancel) ...[
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () => AppDialog.confirm(
                                    context,
                                    title: 'Cancel Booking',
                                    message:
                                        'Are you sure you want to cancel this booking?',
                                    onConfirm: () =>
                                        context.read<BookingCubit>().cancelBooking(
                                              b.id,
                                              b.ticketTypeId,
                                              b.seats.length,
                                            ),
                                    confirmLabel: 'Cancel Booking',
                                    isDanger: true,
                                  ),
                                  icon: const Icon(Icons.cancel_outlined,
                                      size: 16, color: AppColors.error),
                                  label: const Text('Cancel',
                                      style:
                                          TextStyle(color: AppColors.error)),
                                  style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: AppColors.error)),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          }
          return const AppEmptyState(message: 'Failed to load bookings.');
        },
      ),
    );
  }
}
