import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/cubits/auth_cubit/auth_cubit.dart';
import '../../../shared/cubits/auth_cubit/auth_state.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_loader.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../cubit/waitlist_cubit.dart';
import '../cubit/waitlist_state.dart';

class WaitlistScreen extends StatefulWidget {
  final String eventId;
  const WaitlistScreen({super.key, required this.eventId});

  @override
  State<WaitlistScreen> createState() => _WaitlistScreenState();
}

class _WaitlistScreenState extends State<WaitlistScreen> {
  @override
  void initState() {
    super.initState();
    final authState = context.read<AuthCubit>().state;
    if (authState is AuthAuthenticated) {
      context
          .read<WaitlistCubit>()
          .checkStatus(widget.eventId, authState.user.uid);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Waitlist'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocConsumer<WaitlistCubit, WaitlistState>(
        listener: (context, state) {
          if (state is WaitlistJoined) {
            AppSnackbar.success(
                context, 'You\'ve joined the waitlist! We\'ll notify you when seats open up.');
          } else if (state is WaitlistLeft) {
            AppSnackbar.info(context, 'You\'ve left the waitlist.');
            final authState = context.read<AuthCubit>().state;
            if (authState is AuthAuthenticated) {
              context
                  .read<WaitlistCubit>()
                  .checkStatus(widget.eventId, authState.user.uid);
            }
          } else if (state is WaitlistError) {
            AppSnackbar.error(context, state.message);
          }
        },
        builder: (context, state) {
          if (state is WaitlistLoading) return const AppLoader.inline();

          final authState = context.read<AuthCubit>().state;
          if (authState is! AuthAuthenticated) {
            return const Center(child: Text('Please log in to join the waitlist.'));
          }

          final myEntry = state is WaitlistStatusLoaded ? state.myEntry :
              state is WaitlistJoined ? state.entry : null;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        myEntry != null
                            ? Icons.access_time
                            : Icons.event_busy_outlined,
                        size: 64,
                        color: myEntry != null
                            ? AppColors.warning
                            : AppColors.textSecondary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        myEntry != null
                            ? 'You\'re on the Waitlist'
                            : 'Event is Sold Out',
                        style: AppTextStyles.heading2,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        myEntry != null
                            ? 'We\'ll notify you by email and push notification if a seat becomes available.'
                            : 'All seats are currently taken. Join the waitlist to be notified if seats open up.',
                        style: AppTextStyles.bodySecondary,
                        textAlign: TextAlign.center,
                      ),
                      if (myEntry != null) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.warning.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              _InfoRow('Joined',
                                  DateFormatter.formatDate(myEntry.joinedAt)),
                              _InfoRow('Status', myEntry.status.toUpperCase()),
                              _InfoRow('Email', myEntry.email),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                if (myEntry == null)
                  AppButton(
                    label: 'Join Waitlist',
                    onPressed: () {
                      context.read<WaitlistCubit>().joinWaitlist(
                            eventId: widget.eventId,
                            attendeeId: authState.user.uid,
                            email: authState.user.email,
                            phone: authState.user.phone,
                          );
                    },
                  )
                else
                  AppButton(
                    label: 'Leave Waitlist',
                    onPressed: () => context
                        .read<WaitlistCubit>()
                        .leaveWaitlist(myEntry.id),
                    variant: ButtonVariant.outlined,
                  ),
              ],
            ),
          );
        },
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
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodySecondary),
          Text(value, style: AppTextStyles.body),
        ],
      ),
    );
  }
}
