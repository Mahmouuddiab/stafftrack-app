import 'package:flutter/material.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import '../../domain/entities/daily_attendance.dart';
import 'attendance_summary.dart';
import 'date_selector.dart';

class AttendanceHeader extends StatelessWidget {
  final DateTime date;
  final DailyAttendance? report;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onPick;

  const AttendanceHeader({
    super.key,
    required this.date,
    required this.report,
    required this.onPrevious,
    required this.onNext,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        MediaQuery.paddingOf(context).top + 12,
        16,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 4, bottom: 14),
            child: Text(
              'Attendance',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          DateSelector(
            date: date,
            onPrevious: onPrevious,
            onNext: onNext,
            onPick: onPick,
          ),
          const SizedBox(height: 12),
          AttendanceSummary(data: report),
        ],
      ),
    );
  }
}