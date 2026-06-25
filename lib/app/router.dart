import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/models/event_model.dart';
import '../core/models/ticket_type_model.dart';
import '../core/services/firestore_service.dart';
import '../core/services/storage_service.dart';
import '../features/admin/screens/admin_dashboard_screen.dart';
import '../features/admin/screens/register_organizer_screen.dart';
import '../features/analytics/cubit/analytics_cubit.dart';
import '../features/analytics/screens/analytics_screen.dart';
import '../features/auth/screens/change_password_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/booking/cubit/booking_cubit.dart';
import '../features/booking/screens/booking_summary_screen.dart';
import '../features/booking/screens/browse_events_screen.dart';
import '../features/booking/screens/my_bookings_screen.dart';
import '../features/booking/screens/seat_picker_screen.dart';
import '../features/checkin/cubit/checkin_cubit.dart';
import '../features/checkin/screens/qr_display_screen.dart';
import '../features/checkin/screens/qr_scanner_screen.dart';
import '../features/events/cubit/event_cubit.dart';
import '../features/events/screens/create_event_screen.dart';
import '../features/events/screens/event_detail_screen.dart';
import '../features/events/screens/event_list_screen.dart';
import '../features/events/screens/ticket_setup_screen.dart';
import '../features/payment/cubit/payment_cubit.dart';
import '../features/payment/screens/payment_screen.dart';
import '../features/payment/screens/payment_success_screen.dart';
import '../features/waitlist/cubit/waitlist_cubit.dart';
import '../features/waitlist/screens/waitlist_screen.dart';
import '../shared/cubits/auth_cubit/auth_cubit.dart';
import '../shared/cubits/auth_cubit/auth_state.dart';

GoRouter buildRouter(AuthCubit authCubit) {
  return GoRouter(
    initialLocation: '/home',
    refreshListenable: _AuthNotifier(authCubit),
    redirect: (context, state) {
      final authState = authCubit.state;
      final location = state.matchedLocation;

      if (authState is AuthInitial || authState is AuthLoading) {
        return location == '/splash' ? null : '/splash';
      }

      if (authState is AuthUnauthenticated) {
        return location == '/home' ? null : '/home';
      }

      if (authState is AuthAuthenticated) {
        final user = authState.user;

        if (user.isFirstLogin && location != '/change-password') {
          return '/change-password';
        }

        if (location == '/home' ||
            location == '/splash' ||
            location == '/') {
          return switch (user.role) {
            'admin' => '/admin',
            'organizer' => '/organizer',
            _ => '/home',
          };
        }

        // Role guards
        if (location.startsWith('/admin') && user.role != 'admin') {
          return '/home';
        }
        if ((location.startsWith('/organizer') ||
                location.contains('/tickets') ||
                location == '/organizer/scanner' ||
                location == '/organizer/analytics') &&
            user.role == 'attendee') {
          return '/home';
        }
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const _SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/change-password',
        builder: (_, __) => const ChangePasswordScreen(),
      ),

      // ── Admin ─────────────────────────────────────────────────────────
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: '/admin/register-organizer',
        builder: (context, __) => const RegisterOrganizerScreen(),
      ),

      // ── Organizer / Events ────────────────────────────────────────────
      GoRoute(
        path: '/organizer',
        builder: (context, __) => BlocProvider(
          create: (_) => EventCubit(
            context.read<FirestoreService>(),
            context.read<StorageService>(),
          ),
          child: const EventListScreen(),
        ),
      ),
      GoRoute(
        path: '/organizer/events/create',
        builder: (context, state) => BlocProvider(
          create: (_) => EventCubit(
            context.read<FirestoreService>(),
            context.read<StorageService>(),
          ),
          child: CreateEventScreen(
            existingEvent: state.extra as EventModel?,
          ),
        ),
      ),
      GoRoute(
        path: '/organizer/events/:id/tickets',
        builder: (context, state) => BlocProvider(
          create: (_) => EventCubit(
            context.read<FirestoreService>(),
            context.read<StorageService>(),
          ),
          child: TicketSetupScreen(eventId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/organizer/scanner',
        builder: (context, __) => BlocProvider(
          create: (_) => CheckinCubit(context.read<FirestoreService>()),
          child: const QrScannerScreen(),
        ),
      ),
      GoRoute(
        path: '/organizer/analytics',
        builder: (context, __) => BlocProvider(
          create: (_) => AnalyticsCubit(
            context.read<FirestoreService>(),
            role: authCubit.state is AuthAuthenticated
                ? (authCubit.state as AuthAuthenticated).user.role
                : 'organizer',
          ),
          child: const AnalyticsScreen(),
        ),
      ),

      // ── Attendee / Events ─────────────────────────────────────────────
      GoRoute(
        path: '/home',
        builder: (context, __) => BlocProvider(
          create: (_) => BookingCubit(context.read<FirestoreService>()),
          child: const BrowseEventsScreen(),
        ),
      ),
      GoRoute(
        path: '/events/:id',
        builder: (context, state) => BlocProvider(
          create: (_) => EventCubit(
            context.read<FirestoreService>(),
            context.read<StorageService>(),
          ),
          child: EventDetailScreen(eventId: state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/events/:id/seats',
        builder: (context, state) => BlocProvider(
          create: (_) => BookingCubit(context.read<FirestoreService>()),
          child: SeatPickerScreen(eventId: state.pathParameters['id']!),
        ),
      ),

      // ── Booking ───────────────────────────────────────────────────────
      GoRoute(
        path: '/booking/summary',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return BlocProvider(
            create: (_) => BookingCubit(context.read<FirestoreService>()),
            child: BookingSummaryScreen(
              event: extra['event'] as EventModel,
              ticketType: extra['ticketType'] as TicketTypeModel,
              seats: List<String>.from(extra['seats'] as List),
            ),
          );
        },
      ),
      GoRoute(
        path: '/booking/payment',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>;
          return BlocProvider(
            create: (_) => PaymentCubit(context.read<FirestoreService>()),
            child: PaymentScreen(
              bookingId: extra['bookingId'] as String,
              event: extra['event'] as EventModel,
              ticketType: extra['ticketType'] as TicketTypeModel,
              seats: List<String>.from(extra['seats'] as List),
              totalInCents: extra['totalInCents'] as int,
            ),
          );
        },
      ),
      GoRoute(
        path: '/booking/success',
        builder: (_, state) {
          final extra = state.extra as Map<String, dynamic>;
          return PaymentSuccessScreen(
            bookingId: extra['bookingId'] as String,
            qrCodeData: extra['qrCodeData'] as String,
            event: extra['event'] as EventModel,
            seats: List<String>.from(extra['seats'] as List),
          );
        },
      ),
      GoRoute(
        path: '/bookings',
        builder: (context, __) => BlocProvider(
          create: (_) => BookingCubit(context.read<FirestoreService>()),
          child: const MyBookingsScreen(),
        ),
      ),
      GoRoute(
        path: '/bookings/:id/qr',
        builder: (_, state) =>
            QrDisplayScreen(bookingId: state.pathParameters['id']!),
      ),

      // ── Waitlist ──────────────────────────────────────────────────────
      GoRoute(
        path: '/waitlist/:eventId',
        builder: (context, state) => BlocProvider(
          create: (_) => WaitlistCubit(context.read<FirestoreService>()),
          child: WaitlistScreen(
              eventId: state.pathParameters['eventId']!),
        ),
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
}

class _AuthNotifier extends ChangeNotifier {
  _AuthNotifier(AuthCubit cubit) {
    cubit.stream.listen((_) => notifyListeners());
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
