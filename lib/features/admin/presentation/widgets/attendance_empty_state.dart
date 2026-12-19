import 'package:flutter/material.dart';
import 'package:staff_track/core/utils/app_colors.dart';

class AttendanceEmptyState extends StatelessWidget {
  final bool isWeekend;
  const AttendanceEmptyState({super.key, required this.isWeekend});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 56),
      child: Column(
        children: [
          Container(
            width: 84,
            height: 84,
            decoration: const BoxDecoration(
              color: AppColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Icon(
              isWeekend ? Icons.weekend_rounded : Icons.search_off_rounded,
              size: 40,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            isWeekend ? 'Weekend' : 'No records',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isWeekend
                ? 'No attendance is expected on this day'
                : 'Nothing matches this filter',
            style: const TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
