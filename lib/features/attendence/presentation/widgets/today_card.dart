import 'package:flutter/material.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import '../../domain/entities/attendance_record.dart';

class TodayCard extends StatelessWidget {
  final AttendanceRecord? record;
  const TodayCard({super.key, required this.record});

  @override
  Widget build(BuildContext context) {
    String time(DateTime? value) => value == null
        ? '--:--'
        : MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(value));

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _item(
            Icons.login_rounded,
            'Check in',
            time(record?.checkIn),
            record?.isLate == true ? 'Late' : null,
          ),
          Container(width: 1, height: 60, color: AppColors.border),
          _item(
            Icons.logout_rounded,
            'Check out',
            time(record?.checkOut),
            record?.isEarlyLeave == true ? 'Early leave' : null,
          ),
        ],
      ),
    );
  }

  Widget _item(IconData icon, String label, String value, String? badge) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: AppColors.primary),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            badge ?? '',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.red,
            ),
          ),
        ],
      ),
    );
  }
}
