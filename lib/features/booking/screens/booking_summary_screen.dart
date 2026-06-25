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
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/ticket_type_chip.dart';
import '../cubit/booking_cubit.dart';
import '../cubit/booking_state.dart';

class BookingSummaryScreen extends StatefulWidget {
  final EventModel event;
  final TicketTypeModel ticketType;
  final List<String> seats;

  const BookingSummaryScreen({
    super.key,
    required this.event,
    required this.ticketType,
    required this.seats,
  });

  @override
  State<BookingSummaryScreen> createState() => _BookingSummaryScreenState();
}

class _BookingSummaryScreenState extends State<BookingSummaryScreen> {
  final _promoController = TextEditingController();
  int _discountInCents = 0;
  String? _appliedPromo;
  bool _creatingBooking = false;

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  void _confirmAndPay(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    if (authState is! AuthAuthenticated) return;
    setState(() => _creatingBooking = true);
    final subtotal = widget.ticketType.priceInCents * widget.seats.length;
    final total = subtotal - _discountInCents;
    context.read<BookingCubit>().createBooking(
          eventId: widget.event.id,
          attendeeId: authState.user.uid,
          ticketTypeId: widget.ticketType.id,
          seats: widget.seats,
          totalAmountInCents: total,
          discountInCents: _discountInCents,
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Booking Summary'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<BookingCubit, BookingState>(
        listener: (context, state) {
          if (state is BookingCreated) {
            setState(() => _creatingBooking = false);
            final subtotal =
                widget.ticketType.priceInCents * widget.seats.length;
            final total = subtotal - _discountInCents;
            context.push('/booking/payment', extra: {
              'bookingId': state.bookingId,
              'event': widget.event,
              'ticketType': widget.ticketType,
              'seats': widget.seats,
              'totalInCents': total,
            });
          } else if (state is PromoApplied) {
            setState(() {
              _discountInCents = state.discountInCents;
              _appliedPromo = state.promoCode;
            });
            AppSnackbar.success(context, 'Promo code applied!');
          } else if (state is PromoError) {
            AppSnackbar.error(context, state.message);
          } else if (state is BookingError) {
            setState(() => _creatingBooking = false);
            AppSnackbar.error(context, state.message);
          }
        },
        builder: (context, state) {
          final subtotal =
              widget.ticketType.priceInCents * widget.seats.length;
          final total = subtotal - _discountInCents;

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Event Details', style: AppTextStyles.heading3),
                      const SizedBox(height: 12),
                      _SummaryRow('Event', widget.event.title),
                      _SummaryRow('Date',
                          DateFormatter.formatDate(widget.event.date)),
                      _SummaryRow('Time', widget.event.time),
                      const Divider(height: 24),
                      Text('Ticket Details', style: AppTextStyles.heading3),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Text('Type: ',
                              style: AppTextStyles.bodySecondary),
                          TicketTypeChip(
                              category: widget.ticketType.category),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _SummaryRow('Seats', widget.seats.join(', ')),
                      _SummaryRow('Quantity', '${widget.seats.length}'),
                      _SummaryRow(
                          'Unit Price',
                          DateFormatter.formatCurrencyFromCents(
                              widget.ticketType.priceInCents)),
                      const Divider(height: 24),
                      Text('Promo Code', style: AppTextStyles.heading3),
                      const SizedBox(height: 12),
                      if (_appliedPromo == null)
                        Row(
                          children: [
                            Expanded(
                              child: AppTextField(
                                label: '',
                                hint: 'Enter promo code',
                                controller: _promoController,
                              ),
                            ),
                            const SizedBox(width: 10),
                            AppButton(
                              label: 'Apply',
                              onPressed: () {
                                if (_promoController.text.trim().isNotEmpty) {
                                  context.read<BookingCubit>().applyPromoCode(
                                        _promoController.text.trim(),
                                        widget.ticketType,
                                        widget.event,
                                        widget.seats,
                                      );
                                }
                              },
                              width: 90,
                            ),
                          ],
                        )
                      else
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                                color: AppColors.success.withOpacity(0.4)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  color: AppColors.success, size: 18),
                              const SizedBox(width: 8),
                              Text('$_appliedPromo applied',
                                  style: const TextStyle(
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      const Divider(height: 24),
                      Text('Price Summary', style: AppTextStyles.heading3),
                      const SizedBox(height: 12),
                      _SummaryRow(
                          'Subtotal',
                          DateFormatter.formatCurrencyFromCents(subtotal)),
                      if (_discountInCents > 0)
                        _SummaryRow(
                            'Discount',
                            '- ${DateFormatter.formatCurrencyFromCents(_discountInCents)}',
                            valueColor: AppColors.success),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total', style: AppTextStyles.heading3),
                          Text(
                            DateFormatter.formatCurrencyFromCents(total),
                            style: AppTextStyles.price,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: AppButton(
                  label: 'Confirm & Pay',
                  isLoading: _creatingBooking || state is BookingLoading,
                  onPressed: _creatingBooking
                      ? null
                      : () => _confirmAndPay(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow(this.label, this.value, {this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: AppTextStyles.bodySecondary),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.body.copyWith(color: valueColor),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
