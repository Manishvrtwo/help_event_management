import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/models/ticket_type_model.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_loader.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/ticket_type_chip.dart';
import '../cubit/booking_cubit.dart';
import '../cubit/booking_state.dart';

class SeatPickerScreen extends StatefulWidget {
  final String eventId;
  const SeatPickerScreen({super.key, required this.eventId});

  @override
  State<SeatPickerScreen> createState() => _SeatPickerScreenState();
}

class _SeatPickerScreenState extends State<SeatPickerScreen> {
  final List<String> _selectedSeats = [];
  TicketTypeModel? _selectedTicketType;

  @override
  void initState() {
    super.initState();
    context.read<BookingCubit>().loadSeatSelection(widget.eventId);
  }

  void _toggleSeat(String seatId, List<String> bookedSeats) {
    if (bookedSeats.contains(seatId)) return;
    setState(() {
      if (_selectedSeats.contains(seatId)) {
        _selectedSeats.remove(seatId);
      } else {
        if (_selectedSeats.length >= 10) {
          AppSnackbar.info(context, 'Maximum 10 seats per booking.');
          return;
        }
        _selectedSeats.add(seatId);
      }
    });
  }

  void _proceedToSummary(SeatSelectionReady state) {
    if (_selectedSeats.isEmpty) {
      AppSnackbar.error(context, 'Please select at least one seat.');
      return;
    }
    if (_selectedTicketType == null) {
      AppSnackbar.error(context, 'Please select a ticket type.');
      return;
    }
    context.read<BookingCubit>().prepareSummary(
          event: state.event,
          ticketType: _selectedTicketType!,
          seats: List.from(_selectedSeats),
        );
    context.push('/booking/summary', extra: {
      'event': state.event,
      'ticketType': _selectedTicketType,
      'seats': List.from(_selectedSeats),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Select Seats'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<BookingCubit, BookingState>(
        builder: (context, state) {
          if (state is BookingLoading) return const AppLoader.inline();
          if (state is! SeatSelectionReady) {
            return const Center(child: Text('Failed to load seats.'));
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ticket Type', style: AppTextStyles.label),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: state.ticketTypes
                            .where((t) => !t.isSoldOut)
                            .map((t) => Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: GestureDetector(
                                    onTap: () => setState(
                                        () => _selectedTicketType = t),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: _selectedTicketType?.id == t.id
                                            ? AppColors.primary
                                            : AppColors.surface,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                        border: Border.all(
                                          color: _selectedTicketType?.id == t.id
                                              ? AppColors.primary
                                              : AppColors.border,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          TicketTypeChip(
                                              category: t.category,
                                              isSelected: _selectedTicketType?.id == t.id),
                                          const SizedBox(height: 4),
                                          Text(
                                            DateFormatter
                                                .formatCurrencyFromCents(
                                                    t.priceInCents),
                                            style: TextStyle(
                                              color: _selectedTicketType?.id ==
                                                      t.id
                                                  ? Colors.white
                                                  : AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            '${t.availableSeats} left',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: _selectedTicketType?.id ==
                                                      t.id
                                                  ? Colors.white70
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _Legend(color: AppColors.surface, border: true, label: 'Available'),
                    const SizedBox(width: 16),
                    _Legend(color: AppColors.primary, label: 'Selected'),
                    const SizedBox(width: 16),
                    _Legend(color: AppColors.border, label: 'Booked'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _SeatMap(
                  bookedSeats: state.bookedSeats,
                  selectedSeats: _selectedSeats,
                  onToggle: (id) => _toggleSeat(id, state.bookedSeats),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    if (_selectedSeats.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Selected: ${_selectedSeats.join(', ')} (${_selectedSeats.length} seat${_selectedSeats.length > 1 ? 's' : ''})',
                          style: AppTextStyles.caption,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    AppButton(
                      label: 'Continue',
                      onPressed: _selectedSeats.isNotEmpty &&
                              _selectedTicketType != null
                          ? () => _proceedToSummary(state)
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SeatMap extends StatelessWidget {
  final List<String> bookedSeats;
  final List<String> selectedSeats;
  final void Function(String) onToggle;

  const _SeatMap({
    required this.bookedSeats,
    required this.selectedSeats,
    required this.onToggle,
  });

  static const rows = ['A', 'B', 'C', 'D', 'E', 'F', 'G', 'H'];
  static const cols = 10;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 8),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text('STAGE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary)),
            ),
            ...rows.map((row) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(
                          width: 18,
                          child: Text(row,
                              style: AppTextStyles.caption,
                              textAlign: TextAlign.center)),
                      const SizedBox(width: 4),
                      ...List.generate(cols, (col) {
                        final seatId = '$row${col + 1}';
                        final isBooked = bookedSeats.contains(seatId);
                        final isSelected = selectedSeats.contains(seatId);
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => onToggle(seatId),
                            child: Container(
                              margin: const EdgeInsets.all(2),
                              height: 28,
                              decoration: BoxDecoration(
                                color: isBooked
                                    ? AppColors.border
                                    : isSelected
                                        ? AppColors.primary
                                        : AppColors.surface,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: isBooked
                                      ? AppColors.border
                                      : isSelected
                                          ? AppColors.primary
                                          : AppColors.textSecondary
                                              .withOpacity(0.4),
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '${col + 1}',
                                  style: TextStyle(
                                    fontSize: 9,
                                    color: isBooked
                                        ? AppColors.textSecondary
                                        : isSelected
                                            ? Colors.white
                                            : AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  final bool border;

  const _Legend(
      {required this.color, required this.label, this.border = false});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
            border: border ? Border.all(color: AppColors.border) : null,
          ),
        ),
        const SizedBox(width: 4),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}
