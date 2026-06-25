import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../shared/cubits/auth_cubit/auth_cubit.dart';
import '../../../shared/cubits/auth_cubit/auth_state.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_dialog.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        actions: [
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
      body: BlocListener<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthUnauthenticated) context.go('/login');
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BlocBuilder<AuthCubit, AuthState>(
                builder: (context, state) {
                  final name = state is AuthAuthenticated
                      ? state.user.name
                      : 'Admin';
                  return Text('Welcome, $name', style: AppTextStyles.heading2);
                },
              ),
              const SizedBox(height: 8),
              Text('Manage your auditorium events',
                  style: AppTextStyles.bodySecondary),
              const SizedBox(height: 24),
              _DashboardAction(
                icon: Icons.person_add_outlined,
                title: 'Register Organizer',
                subtitle: 'Add a new event organizer account',
                color: AppColors.primary,
                onTap: () => context.push('/admin/register-organizer'),
              ),
              const SizedBox(height: 12),
              _DashboardAction(
                icon: Icons.event_outlined,
                title: 'All Events',
                subtitle: 'View and manage all events',
                color: AppColors.secondary,
                onTap: () => context.push('/organizer'),
              ),
              const SizedBox(height: 12),
              _DashboardAction(
                icon: Icons.qr_code_scanner,
                title: 'QR Scanner',
                subtitle: 'Scan attendee QR codes for check-in',
                color: AppColors.success,
                onTap: () => context.push('/organizer/scanner'),
              ),
              const SizedBox(height: 12),
              _DashboardAction(
                icon: Icons.bar_chart_outlined,
                title: 'Analytics',
                subtitle: 'View auditorium utilization reports',
                color: AppColors.info,
                onTap: () => context.push('/organizer/analytics'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _DashboardAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.heading3),
                const SizedBox(height: 2),
                Text(subtitle, style: AppTextStyles.bodySecondary),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textSecondary),
        ],
      ),
    );
  }
}
