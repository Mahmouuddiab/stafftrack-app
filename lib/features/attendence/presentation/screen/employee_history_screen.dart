import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff_track/core/error/app_exception.dart';
import 'package:staff_track/core/utils/app_colors.dart';
import 'package:staff_track/core/utils/date_format.dart';
import '../providers/attendance_providers.dart';
import '../widgets/history_item_card.dart';
import '../widgets/history_summary.dart';
import '../widgets/range_filter_bar.dart';

class EmployeeHistoryScreen extends ConsumerStatefulWidget {
  const EmployeeHistoryScreen({super.key});

  @override
  ConsumerState<EmployeeHistoryScreen> createState() =>
      _EmployeeHistoryScreenState();
}

class _EmployeeHistoryScreenState extends ConsumerState<EmployeeHistoryScreen> {
  HistoryRange _range = HistoryRange.last30;
  DateTimeRange? _custom;

  HistoryQuery get _query {
    final now = DateTime.now();
    switch (_range) {
      case HistoryRange.last7:
        return (
        from: isoDate(now.subtract(const Duration(days: 6))),
        to: isoDate(now),
        );
      case HistoryRange.last30:
        return (
        from: isoDate(now.subtract(const Duration(days: 29))),
        to: isoDate(now),
        );
      case HistoryRange.thisMonth:
        return (
        from: isoDate(DateTime(now.year, now.month, 1)),
        to: isoDate(now),
        );
      case HistoryRange.custom:
        final c = _custom;
        return c == null
            ? (from: null, to: null)
            : (from: isoDate(c.start), to: isoDate(c.end));
    }
  }

  Future<void> _select(HistoryRange range) async {
    if (range == HistoryRange.custom) {
      final picked = await showDateRangePicker(
        context: context,
        firstDate: DateTime(2024),
        lastDate: DateTime.now(),
        initialDateRange: _custom,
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
      if (picked == null) return;
      setState(() {
        _custom = picked;
        _range = range;
      });
      return;
    }
    setState(() => _range = range);
  }

  @override
  Widget build(BuildContext context) {
    final history = ref.watch(attendanceHistoryProvider(_query));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My attendance'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.white,
      ),
      body: Column(
        children: [
          const SizedBox(height: 14),
          RangeFilterBar(selected: _range, onChanged: _select),
          if (_range == HistoryRange.custom && _custom != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text(
                '${formatDate(_custom!.start)}  -  ${formatDate(_custom!.end)}',
                style: const TextStyle(color: AppColors.textSecondary),
              ),
            ),
          const SizedBox(height: 12),
          Expanded(
            child: history.when(
              loading: () => const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        e is ServerException
                            ? e.message
                            : 'Something went wrong',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => ref
                            .invalidate(attendanceHistoryProvider(_query)),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                        ),
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
                ),
              ),
              data: (list) {
                final records = [...list]
                  ..sort((a, b) => b.workDate.compareTo(a.workDate));

                return RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () =>
                      ref.refresh(attendanceHistoryProvider(_query).future),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      HistorySummary(records: records),
                      const SizedBox(height: 16),
                      if (records.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 48),
                          child: Column(
                            children: [
                              Icon(
                                Icons.event_busy_rounded,
                                size: 48,
                                color: AppColors.textSecondary,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'No records in this period',
                                style: TextStyle(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        for (final r in records) HistoryItemCard(record: r),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
