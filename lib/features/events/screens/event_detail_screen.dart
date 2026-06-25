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
import '../../../shared/widgets/app_loader.dart';
import '../../../shared/widgets/ticket_type_chip.dart';
import '../cubit/event_cubit.dart';
import '../cubit/event_state.dart';

class EventDetailScreen extends StatefulWidget {
  final String eventId;
  const EventDetailScreen({super.key, required this.eventId});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<EventCubit>().loadEventDetail(widget.eventId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<EventCubit, EventState>(
        builder: (context, state) {
          if (state is EventLoading) return const AppLoader.inline();
          if (state is EventDetailLoaded) {
            return _EventDetailContent(
                event: state.event, ticketTypes: state.ticketTypes);
          }
          return const Center(child: Text('Failed to load event details.'));
        },
      ),
    );
  }
}

class _EventDetailContent extends StatelessWidget {
  final EventModel event;
  final List<TicketTypeModel> ticketTypes;

  const _EventDetailContent(
      {required this.event, required this.ticketTypes});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state;
    final isAttendee =
        authState is AuthAuthenticated && authState.user.role == 'attendee';

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: event.posterUrl != null ? 220 : 120,
          pinned: true,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(event.title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            background: event.posterUrl != null
                ? Image.network(event.posterUrl!, fit: BoxFit.cover)
                : Container(color: AppColors.primary),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(DateFormatter.formatDate(event.date),
                        style: AppTextStyles.body),
                    const SizedBox(width: 16),
                    const Icon(Icons.access_time,
                        size: 18, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(event.time, style: AppTextStyles.body),
                  ],
                ),
                const SizedBox(height: 16),
                Text('About This Event', style: AppTextStyles.heading3),
                const SizedBox(height: 8),
                Text(event.description, style: AppTextStyles.body),
                if (ticketTypes.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text('Available Tickets', style: AppTextStyles.heading3),
                  const SizedBox(height: 12),
                  ...ticketTypes.map((t) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border:
                                Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              TicketTypeChip(category: t.category),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                        DateFormatter.formatCurrencyFromCents(
                                            t.priceInCents),
                                        style: AppTextStyles.price
                                            .copyWith(fontSize: 16)),
                                    Text(
                                        '${t.availableSeats} seats available',
                                        style: AppTextStyles.caption),
                                  ],
                                ),
                              ),
                              if (t.isSoldOut)
                                const Text('Sold Out',
                                    style: TextStyle(
                                        color: AppColors.error,
                                        fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      )),
                ],
                const SizedBox(height: 24),
                if (isAttendee)
                  AppButton(
                    label: ticketTypes.any((t) => !t.isSoldOut)
                        ? 'Book Tickets'
                        : 'Join Waitlist',
                    onPressed: () {
                      if (ticketTypes.any((t) => !t.isSoldOut)) {
                        context.push('/events/${event.id}/seats',
                            extra: ticketTypes);
                      } else {
                        context.push('/waitlist/${event.id}');
                      }
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
