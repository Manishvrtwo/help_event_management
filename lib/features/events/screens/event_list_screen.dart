import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/cubits/auth_cubit/auth_cubit.dart';
import '../../../shared/cubits/auth_cubit/auth_state.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_loader.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/event_card.dart';
import '../cubit/event_cubit.dart';
import '../cubit/event_state.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthCubit>().state;
      if (authState is AuthAuthenticated) {
        context.read<EventCubit>().loadOrganizerEvents(authState.user.uid);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Events'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () => context.push('/organizer/scanner'),
            tooltip: 'QR Scanner',
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => context.push('/organizer/analytics'),
            tooltip: 'Analytics',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => AppDialog.confirm(
              context,
              title: 'Logout',
              message: 'Are you sure you want to logout?',
              onConfirm: () => context.read<AuthCubit>().signOut(),
              confirmLabel: 'Logout',
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/organizer/events/create'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('New Event'),
      ),
      body: BlocConsumer<EventCubit, EventState>(
        listener: (context, state) {
          if (state is EventDeleted) {
            AppSnackbar.success(context, 'Event deleted successfully.');
            final authState = context.read<AuthCubit>().state;
            if (authState is AuthAuthenticated) {
              context.read<EventCubit>().loadOrganizerEvents(authState.user.uid);
            }
          } else if (state is EventError) {
            AppSnackbar.error(context, state.message);
          }
        },
        builder: (context, state) {
          if (state is EventLoading) return const AppLoader.inline();
          if (state is EventsLoaded) {
            if (state.events.isEmpty) {
              return const AppEmptyState(
                message: 'No events yet. Tap + to create your first event.',
                icon: Icons.event_outlined,
              );
            }
            return ListView.builder(
              itemCount: state.events.length,
              padding: const EdgeInsets.only(top: 8, bottom: 80),
              itemBuilder: (_, i) {
                final event = state.events[i];
                return EventCard(
                  event: event,
                  showOrganizerActions: true,
                  onTap: () => context.push('/events/${event.id}'),
                  onEdit: () =>
                      context.push('/organizer/events/create', extra: event),
                  onDelete: () => AppDialog.confirm(
                    context,
                    title: 'Delete Event',
                    message:
                        'Are you sure you want to delete "${event.title}"?',
                    onConfirm: () =>
                        context.read<EventCubit>().deleteEvent(event.id),
                    confirmLabel: 'Delete',
                    isDanger: true,
                  ),
                );
              },
            );
          }
          return const AppEmptyState(message: 'No events found.');
        },
      ),
    );
  }
}
