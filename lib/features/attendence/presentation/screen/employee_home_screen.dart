import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import 'package:staff_track/features/auth/presentation/widgets/logout_button.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../../domain/entities/attendance_record.dart';
import '../providers/attendance_providers.dart';
import '../widgets/attendance_button.dart';
import '../widgets/today_card.dart';

class EmployeeHomeScreen extends ConsumerWidget {
  const EmployeeHomeScreen({super.key});

  Future<void> _submit(WidgetRef ref, bool isCheckIn) async {
    final controller = ref.read(attendanceControllerProvider.notifier);
    final ok = await (isCheckIn ? controller.checkIn() : controller.checkOut());
    if (!ok) return;

    AppSnackBar.success(
      isCheckIn ? 'Checked in successfully' : 'Checked out successfully',
    );
  }

  AttendanceRecord? _today(List<AttendanceRecord> records) {
    final now = DateTime.now();
    final key =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';

    for (final record in records) {
      if (record.workDate == key) return record;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(attendanceControllerProvider, (_, next) {
      if (next is AsyncError) {
        final e = next.error;
        AppSnackBar.error(
          e is ServerException ? e.message : 'Something went wrong',
        );
      }
    });

    final records = ref.watch(myAttendanceProvider);
    final busy =
        ref.watch(attendanceControllerProvider).isLoading || records.isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('StaffTrack'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
        actions: [
          IconButton(
            tooltip: 'History',
            onPressed: () => context.push(AppRoutes.history),
            icon: const Icon(Icons.history_rounded),
          ),
          const LogoutButton(),
        ],
      ),
      body: records.when(
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
        error: (e, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(e is ServerException ? e.message : 'Something went wrong'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => ref.invalidate(myAttendanceProvider),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                child: const Text('Try again'),
              ),
            ],
          ),
        ),
        data: (list) {
          final today = _today(list);
          final isCheckIn = today?.checkIn == null;
          final isDone = today?.checkIn != null && today?.checkOut != null;

          return RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () => ref.refresh(myAttendanceProvider.future),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(24),
              children: [
                TodayCard(record: today),
                const SizedBox(height: 56),
                if (isDone) ...[
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 140,
                    color: AppColors.success,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Done for today',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ] else ...[
                  Center(
                    child: AttendanceButton(
                      label: isCheckIn ? 'Check in' : 'Check out',
                      isLoading: busy,
                      onTap: () => _submit(ref, isCheckIn),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    isCheckIn
                        ? 'Tap to record your arrival'
                        : 'Tap to record your leaving',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
