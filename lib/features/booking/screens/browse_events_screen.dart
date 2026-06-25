import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/cubits/auth_cubit/auth_cubit.dart';
import '../../../shared/widgets/app_dialog.dart';
import '../../../shared/widgets/app_empty_state.dart';
import '../../../shared/widgets/app_loader.dart';
import '../../../shared/widgets/event_card.dart';
import '../cubit/booking_cubit.dart';
import '../cubit/booking_state.dart';

class BrowseEventsScreen extends StatefulWidget {
  const BrowseEventsScreen({super.key});

  @override
  State<BrowseEventsScreen> createState() => _BrowseEventsScreenState();
}

class _BrowseEventsScreenState extends State<BrowseEventsScreen> {
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    context.read<BookingCubit>().loadBrowseEvents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Browse Events'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.confirmation_number_outlined),
            onPressed: () => context.push('/bookings'),
            tooltip: 'My Bookings',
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
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search events...',
                hintStyle:
                    const TextStyle(color: Colors.white70),
                prefixIcon: const Icon(Icons.search, color: Colors.white70),
                filled: true,
                fillColor: Colors.white.withOpacity(0.2),
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: BlocBuilder<BookingCubit, BookingState>(
        builder: (context, state) {
          if (state is BookingLoading) return const AppLoader.inline();
          if (state is BrowseEventsLoaded) {
            final events = _searchQuery.isEmpty
                ? state.events
                : state.events
                    .where((e) =>
                        e.title.toLowerCase().contains(_searchQuery) ||
                        e.description.toLowerCase().contains(_searchQuery))
                    .toList();

            if (events.isEmpty) {
              return AppEmptyState(
                message: _searchQuery.isEmpty
                    ? 'No events available right now.'
                    : 'No events match "$_searchQuery".',
                icon: Icons.event_outlined,
              );
            }

            return ListView.builder(
              itemCount: events.length,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemBuilder: (_, i) => EventCard(
                event: events[i],
                onTap: () => context.push('/events/${events[i].id}'),
              ),
            );
          }
          if (state is BookingError) {
            return AppEmptyState(
              message: state.message,
              icon: Icons.error_outline,
            );
          }
          return const AppEmptyState(message: 'Loading events...');
        },
      ),
    );
  }
}
