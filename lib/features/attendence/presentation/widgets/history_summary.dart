import 'package:flutter/material.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import '../../domain/entities/attendance_record.dart';

class HistorySummary extends StatelessWidget {
  final List<AttendanceRecord> records;
  const HistorySummary({super.key, required this.records});

  @override
  Widget build(BuildContext context) {
    final attended = records.where((r) => r.checkIn != null).length;
    final late = records.where((r) => r.isLate).length;
    final early = records.where((r) => r.isEarlyLeave).length;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            _Stat('Days', attended, AppColors.primary),
            const VerticalDivider(width: 1, color: AppColors.border),
            _Stat('Late', late, const Color(0xFFB45309)),
            const VerticalDivider(width: 1, color: AppColors.border),
            _Stat('Early leave', early, AppColors.red),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _Stat(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$value',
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
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
