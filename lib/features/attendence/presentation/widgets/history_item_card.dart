import 'package:flutter/material.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import 'package:staff_track/core/utils/date_format.dart';

import '../../domain/entities/attendance_record.dart';

class HistoryItemCard extends StatelessWidget {
  final AttendanceRecord record;
  const HistoryItemCard({super.key, required this.record});

  String? get _worked {
    final a = record.checkIn;
    final b = record.checkOut;
    if (a == null || b == null || b.isBefore(a)) return null;
    final d = b.difference(a);
    return '${d.inHours}h ${(d.inMinutes % 60).toString().padLeft(2, '0')}m';
  }

  @override
  Widget build(BuildContext context) {
    final date = DateTime.tryParse(record.workDate) ?? DateTime.now();
    final worked = _worked;

    String time(DateTime? v) => v == null
        ? '--:--'
        : MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(v));

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 58,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Text(
                  weekdayShort(date),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  '${date.day}',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                Text(
                  monthShort(date),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(Icons.login_rounded, 'In', time(record.checkIn)),
                const SizedBox(height: 6),
                _line(Icons.logout_rounded, 'Out', time(record.checkOut)),
                const SizedBox(height: 6),
                _line(Icons.timelapse_rounded, 'Worked', worked ?? '--'),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (record.isLate)
                const _Badge('Late', Color(0xFFB45309))
              else if (record.checkIn != null)
                const _Badge('On time', AppColors.success),
              if (record.isEarlyLeave) ...[
                const SizedBox(height: 6),
                const _Badge('Early leave', AppColors.red),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _line(IconData icon, String label, String value) => Row(
    children: [
      Icon(icon, size: 15, color: AppColors.textSecondary),
      const SizedBox(width: 6),
      Text(
        '$label  ',
        style: const TextStyle(
          fontSize: 13,
          color: AppColors.textSecondary,
        ),
      ),
      Text(
        value,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: AppColors.textPrimary,
        ),
      ),
    ],
  );
}

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge(this.text, this.color);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 11.5,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    ),
  );
}
