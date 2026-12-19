import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import '../../../../core/error/app_exception.dart';
import '../providers/admin_providers.dart';
import '../widgets/attendance_empty_state.dart';
import '../widgets/attendance_header.dart';
import '../widgets/attendance_item_card.dart';
import '../widgets/date_selector.dart';
import '../widgets/status_filter_bar.dart';

class AdminAttendanceScreen extends ConsumerStatefulWidget {
  const AdminAttendanceScreen({super.key});

  @override
  ConsumerState<AdminAttendanceScreen> createState() =>
      _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends ConsumerState<AdminAttendanceScreen> {
  String _filter = 'All';

  void _setDate(DateTime value) =>
      ref.read(selectedDateProvider.notifier).state = value;

  void _moveDay(int delta) {
    final next = ref.read(selectedDateProvider).add(Duration(days: delta));
    final today = DateTime.now();
    if (next.isAfter(today) && !isSameDay(next, today)) return;
    _setDate(next);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: ref.read(selectedDateProvider),
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: AppColors.primary,
            onPrimary: AppColors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) _setDate(picked);
  }

  @override
  Widget build(BuildContext context) {
    final date = ref.watch(selectedDateProvider);
    final data = ref.watch(dailyAttendanceProvider);
    final report = data.value;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            AttendanceHeader(
              date: date,
              report: report,
              onPrevious: () => _moveDay(-1),
              onNext: () => _moveDay(1),
              onPick: _pickDate,
            ),
            const SizedBox(height: 16),
            StatusFilterBar(
              report: report,
              selected: _filter,
              onChanged: (value) => setState(() => _filter = value),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: data.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                ),
                error: (e, _) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.cloud_off_rounded,
                          size: 48,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          e is ServerException
                              ? e.message
                              : 'Something went wrong',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: () =>
                              ref.invalidate(dailyAttendanceProvider),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                          ),
                          child: const Text('Try again'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (r) {
                  final items = _filter == 'All'
                      ? r.items
                      : r.items
                      .where(
                        (i) =>
                    i.status.toLowerCase() ==
                        _filter.toLowerCase(),
                  )
                      .toList();

                  return RefreshIndicator(
                    color: AppColors.primary,
                    onRefresh: () =>
                        ref.refresh(dailyAttendanceProvider.future),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      children: [
                        if (items.isEmpty)
                          AttendanceEmptyState(isWeekend: r.isWeekend)
                        else
                          for (final item in items)
                            AttendanceItemCard(item: item),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}