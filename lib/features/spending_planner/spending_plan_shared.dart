import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Picks an icon for a spending plan from its type, falling back to keywords in
/// its name. Indonesian terms are matched alongside English, since that is
/// what the user actually types.
IconData bucketIconFor(String? type, String name) {
  final s = '${type ?? ''} $name'.toLowerCase();
  if (s.contains('holiday') ||
      s.contains('vacation') ||
      s.contains('trip') ||
      s.contains('travel') ||
      s.contains('liburan')) {
    return Icons.flight_takeoff_outlined;
  }
  if (s.contains('wedding') || s.contains('nikah') || s.contains('kawin')) {
    return Icons.favorite_outline;
  }
  if (s.contains('home') ||
      s.contains('house') ||
      s.contains('rumah') ||
      s.contains('office')) {
    return Icons.chair_outlined;
  }
  if (s.contains('gadget') ||
      s.contains('laptop') ||
      s.contains('phone') ||
      s.contains('computer')) {
    return Icons.devices_outlined;
  }
  if (s.contains('education') ||
      s.contains('school') ||
      s.contains('course') ||
      s.contains('kuliah')) {
    return Icons.school_outlined;
  }
  if (s.contains('vehicle') ||
      s.contains('car') ||
      s.contains('mobil') ||
      s.contains('motor')) {
    return Icons.directions_car_outlined;
  }
  if (s.contains('baby') || s.contains('bayi') || s.contains('anak')) {
    return Icons.child_friendly_outlined;
  }
  if (s.contains('ramadan') || s.contains('lebaran') || s.contains('eid')) {
    return Icons.mosque_outlined;
  }
  return Icons.checklist_outlined;
}

class PlanStatusChip extends StatelessWidget {
  final String status;

  const PlanStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final Color bg;
    final Color fg;
    final String label;

    switch (status) {
      case 'ACTIVE':
        bg = AppColors.investment.withValues(alpha: 0.12);
        fg = AppColors.investment;
        label = 'Active';
      case 'COMPLETED':
        bg = AppColors.income.withValues(alpha: 0.12);
        fg = AppColors.income;
        label = 'Completed';
      default:
        bg = Colors.grey.withValues(alpha: 0.12);
        fg = Colors.grey.shade600;
        label = 'Cancelled';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
