import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_text_styles.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/cubits/auth_cubit/auth_cubit.dart';
import '../../../shared/cubits/auth_cubit/auth_state.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/app_loader.dart';
import '../cubit/analytics_cubit.dart';
import '../cubit/analytics_state.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authState = context.read<AuthCubit>().state;
      if (authState is AuthAuthenticated) {
        context.read<AnalyticsCubit>().loadAnalytics(
              organizerId: authState.user.role == 'organizer'
                  ? authState.user.uid
                  : null,
            );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Analytics'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<AnalyticsCubit, AnalyticsState>(
        builder: (context, state) {
          if (state is AnalyticsLoading) return const AppLoader.inline();
          if (state is AnalyticsError) {
            return Center(child: Text(state.message));
          }
          if (state is! AnalyticsLoaded) {
            return const AppLoader.inline();
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.events.isNotEmpty) ...[
                  Text('Select Event', style: AppTextStyles.label),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    value: state.selectedEvent?.id ?? state.events.first.id,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: AppColors.border)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                    items: state.events
                        .map((e) => DropdownMenuItem(
                              value: e.id,
                              child: Text(e.title,
                                  overflow: TextOverflow.ellipsis),
                            ))
                        .toList(),
                    onChanged: (id) {
                      final event =
                          state.events.firstWhere((e) => e.id == id);
                      context.read<AnalyticsCubit>().selectEvent(event);
                    },
                  ),
                  const SizedBox(height: 20),
                ],
                Text('Summary', style: AppTextStyles.heading3),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        label: 'Tickets Sold',
                        value: '${state.totalTicketsSold}',
                        icon: Icons.confirmation_number,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatCard(
                        label: 'Revenue',
                        value: DateFormatter.formatCurrencyFromCents(
                            state.totalRevenueInCents),
                        icon: Icons.payments_outlined,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                if (state.dailySales.isNotEmpty) ...[
                  Text('Daily Sales', style: AppTextStyles.heading3),
                  const SizedBox(height: 12),
                  AppCard(
                    child: SizedBox(
                      height: 200,
                      child: _DailySalesChart(data: state.dailySales),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                if (state.bookings.isNotEmpty) ...[
                  Text('Booking Trend', style: AppTextStyles.heading3),
                  const SizedBox(height: 12),
                  AppCard(
                    child: SizedBox(
                      height: 200,
                      child: _BookingPieChart(bookings: state.bookings),
                    ),
                  ),
                ],
                if (state.bookings.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text('No booking data available.',
                          style: AppTextStyles.bodySecondary),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyles.heading2.copyWith(color: color)),
          Text(label, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}

class _DailySalesChart extends StatelessWidget {
  final Map<DateTime, int> data;
  const _DailySalesChart({required this.data});

  @override
  Widget build(BuildContext context) {
    final sorted = data.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final maxY = sorted.isEmpty
        ? 10.0
        : sorted.map((e) => e.value).reduce((a, b) => a > b ? a : b).toDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY + 2,
        barGroups: sorted.asMap().entries.map((entry) {
          return BarChartGroupData(
            x: entry.key,
            barRods: [
              BarChartRodData(
                toY: entry.value.value.toDouble(),
                color: AppColors.primary,
                width: 16,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4)),
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, _) {
                if (v.toInt() < sorted.length) {
                  return Text(
                    '${sorted[v.toInt()].key.day}/${sorted[v.toInt()].key.month}',
                    style: const TextStyle(fontSize: 9),
                  );
                }
                return const Text('');
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (v, _) =>
                  Text('${v.toInt()}', style: const TextStyle(fontSize: 10)),
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
      ),
    );
  }
}

class _BookingPieChart extends StatelessWidget {
  final List bookings;
  const _BookingPieChart({required this.bookings});

  @override
  Widget build(BuildContext context) {
    final confirmed = bookings.where((b) => b.status == 'confirmed').length;
    final checkedIn = bookings.where((b) => b.status == 'checked_in').length;
    final total = confirmed + checkedIn;
    if (total == 0) return const Center(child: Text('No data'));

    return PieChart(
      PieChartData(
        sections: [
          PieChartSectionData(
            value: confirmed.toDouble(),
            color: AppColors.primary,
            title: 'Confirmed\n$confirmed',
            radius: 80,
            titleStyle: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
          PieChartSectionData(
            value: checkedIn.toDouble(),
            color: AppColors.success,
            title: 'Checked In\n$checkedIn',
            radius: 80,
            titleStyle: const TextStyle(
                color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
        sectionsSpace: 2,
        centerSpaceRadius: 30,
      ),
    );
  }
}
