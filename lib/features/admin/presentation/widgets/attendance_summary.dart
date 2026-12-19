import 'package:flutter/material.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import '../../domain/entities/daily_attendance.dart';

class AttendanceSummary extends StatelessWidget {
  final DailyAttendance? data;
  const AttendanceSummary({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final d = data;
    final total = d?.total ?? 0;
    final came = (d?.present ?? 0) + (d?.late ?? 0);
    final rate = total == 0 ? 0.0 : came / total;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          IntrinsicHeight(
            child: Row(
              children: [
                _Stat('Present', d?.present, AppColors.success),
                const VerticalDivider(width: 1, color: AppColors.border),
                _Stat('Late', d?.late, const Color(0xFFB45309)),
                const VerticalDivider(width: 1, color: AppColors.border),
                _Stat('Absent', d?.absent, AppColors.red),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      'Attendance rate',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${(rate * 100).round()}%  ($came/$total)',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: rate,
                    minHeight: 7,
                    backgroundColor: AppColors.primaryLight,
                    valueColor:
                    const AlwaysStoppedAnimation(AppColors.success),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int? value;
  final Color color;
  const _Stat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value?.toString() ?? '-',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}