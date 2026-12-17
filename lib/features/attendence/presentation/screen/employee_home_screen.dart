import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import '../../../../core/error/app_exception.dart';
import '../../../../core/widgets/app_snackbar.dart';
import '../providers/attendance_providers.dart';
import '../widgets/attendance_button.dart';

class EmployeeHomeScreen extends ConsumerStatefulWidget {
  const EmployeeHomeScreen({super.key});

  @override
  ConsumerState<EmployeeHomeScreen> createState() => _EmployeeHomeScreenState();
}

class _EmployeeHomeScreenState extends ConsumerState<EmployeeHomeScreen> {
  bool _isCheckIn = true;

  Future<void> _submit() async {
    final isCheckIn = _isCheckIn;
    final controller = ref.read(attendanceControllerProvider.notifier);
    final ok = await (isCheckIn ? controller.checkIn() : controller.checkOut());
    if (!ok || !mounted) return;

    AppSnackBar.success(
      isCheckIn ? 'Checked in successfully' : 'Checked out successfully',
    );
    if (isCheckIn) setState(() => _isCheckIn = false);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(attendanceControllerProvider, (_, next) {
      if (next is AsyncError) {
        final e = next.error;
        AppSnackBar.error(
          e is ServerException ? e.message : 'Something went wrong',
        );
      }
    });

    final loading = ref.watch(attendanceControllerProvider).isLoading;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('StaffTrack'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: true,
                  label: Text('Check in'),
                  icon: Icon(Icons.login_rounded),
                ),
                ButtonSegment(
                  value: false,
                  label: Text('Check out'),
                  icon: Icon(Icons.logout_rounded),
                ),
              ],
              selected: {_isCheckIn},
              showSelectedIcon: false,
              onSelectionChanged: loading
                  ? null
                  : (value) => setState(() => _isCheckIn = value.first),
              style: SegmentedButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.primary,
                selectedBackgroundColor: AppColors.primary,
                selectedForegroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.border),
              ),
            ),
            const SizedBox(height: 48),
            AttendanceButton(
              label: _isCheckIn ? 'Check in' : 'Check out',
              isLoading: loading,
              onTap: _submit,
            ),
            const SizedBox(height: 28),
            Text(
              _isCheckIn
                  ? 'Tap to record your arrival'
                  : 'Tap to record your leaving',
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}