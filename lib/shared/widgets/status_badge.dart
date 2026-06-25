import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge({super.key, required this.status});

  Color get _color => switch (status.toLowerCase()) {
        'confirmed' => AppColors.success,
        'cancelled' => AppColors.error,
        'waiting' => AppColors.warning,
        'checked_in' => AppColors.info,
        'active' => AppColors.success,
        'completed' => AppColors.textSecondary,
        'pending' => AppColors.warning,
        _ => AppColors.textSecondary,
      };

  String get _label => switch (status.toLowerCase()) {
        'confirmed' => 'Confirmed',
        'cancelled' => 'Cancelled',
        'waiting' => 'Waiting',
        'checked_in' => 'Checked In',
        'active' => 'Active',
        'completed' => 'Completed',
        'pending' => 'Pending',
        _ => status,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.5)),
      ),
      child: Text(
        _label,
        style: TextStyle(
            color: _color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}
