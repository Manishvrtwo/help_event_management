import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/models/event_model.dart';
import '../../../core/models/ticket_type_model.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/cubits/auth_cubit/auth_cubit.dart';
import '../../../shared/cubits/auth_cubit/auth_state.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../cubit/payment_cubit.dart';
import '../cubit/payment_state.dart';

class PaymentScreen extends StatefulWidget {
  final String bookingId;
  final EventModel event;
  final TicketTypeModel ticketType;
  final List<String> seats;
  final int totalInCents;

  const PaymentScreen({
    super.key,
    required this.bookingId,
    required this.event,
    required this.ticketType,
    required this.seats,
    required this.totalInCents,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'credit_card';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Payment'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<PaymentCubit, PaymentState>(
        listener: (context, state) {
          if (state is PaymentSuccess) {
            context.go('/booking/success', extra: {
              'bookingId': state.bookingId,
              'qrCodeData': state.qrCodeData,
              'event': widget.event,
              'seats': widget.seats,
            });
          } else if (state is PaymentFailed) {
            AppSnackbar.error(context, state.message);
          }
        },
        builder: (context, state) {
          final isProcessing = state is PaymentProcessing;
          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Order Summary', style: AppTextStyles.heading3),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            _Row('Event', widget.event.title),
                            _Row('Seats', widget.seats.join(', ')),
                            _Row('Quantity', '${widget.seats.length}'),
                            const Divider(),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Total', style: AppTextStyles.heading3),
                                Text(
                                  DateFormatter.formatCurrencyFromCents(
                                      widget.totalInCents),
                                  style: AppTextStyles.price,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text('Payment Method', style: AppTextStyles.heading3),
                      const SizedBox(height: 12),
                      ...[
                        ('credit_card', 'Credit / Debit Card',
                            Icons.credit_card),
                        ('ewallet', 'E-Wallet', Icons.account_balance_wallet),
                        ('online_banking', 'Online Banking',
                            Icons.account_balance),
                      ].map(
                        (m) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _selectedMethod = m.$1),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _selectedMethod == m.$1
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: _selectedMethod == m.$1 ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(m.$3,
                                      color: _selectedMethod == m.$1
                                          ? AppColors.primary
                                          : AppColors.textSecondary),
                                  const SizedBox(width: 12),
                                  Text(m.$2, style: AppTextStyles.body),
                                  const Spacer(),
                                  if (_selectedMethod == m.$1)
                                    const Icon(Icons.check_circle,
                                        color: AppColors.primary),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: AppButton(
                  label: isProcessing
                      ? 'Processing...'
                      : 'Pay ${DateFormatter.formatCurrencyFromCents(widget.totalInCents)}',
                  isLoading: isProcessing,
                  onPressed: isProcessing
                      ? null
                      : () {
                          final authState = context.read<AuthCubit>().state;
                          if (authState is AuthAuthenticated) {
                            context.read<PaymentCubit>().processPayment(
                                  bookingId: widget.bookingId,
                                  amountInCents: widget.totalInCents,
                                  method: _selectedMethod,
                                  attendeeId: authState.user.uid,
                                );
                          }
                        },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodySecondary),
          Flexible(
              child: Text(value,
                  style: AppTextStyles.body, textAlign: TextAlign.end)),
        ],
      ),
    );
  }
}
