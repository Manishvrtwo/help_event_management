import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class TicketTypeChip extends StatelessWidget {
  final String category;
  final bool isSelected;
  final VoidCallback? onTap;

  const TicketTypeChip({
    super.key,
    required this.category,
    this.isSelected = false,
    this.onTap,
  });

  Color get _color => switch (category.toLowerCase()) {
        'vip' => AppColors.vip,
        'senior' => AppColors.senior,
        'child' => AppColors.child,
        _ => AppColors.general,
      };

  String get _label => switch (category.toLowerCase()) {
        'vip' => 'VIP',
        'senior' => 'Senior Citizen',
        'child' => 'Child',
        _ => 'General',
      };

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? _color : _color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _color),
        ),
        child: Text(
          _label,
          style: TextStyle(
            color: isSelected ? Colors.white : _color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
