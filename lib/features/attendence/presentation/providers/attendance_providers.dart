import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/ds/attendance_ds.dart';
import '../../data/ds/attendance_signer_ds.dart';
import '../../data/ds/location_ds.dart';
import '../../data/repository/attendance_repository_impl.dart';
import '../../domain/entities/attendance_record.dart';
import '../../domain/repository/attendance_repository.dart';
import '../../domain/usecase/check_in_usecase.dart';
import '../../domain/usecase/check_out_usecase.dart';
import '../../domain/usecase/get_my_attendance_usecase.dart';
import '../../domain/usecase/get_my_attendances_usecase.dart';

final attendanceRepositoryProvider = Provider<AttendanceRepository>(
      (ref) => AttendanceRepositoryImpl(
    AttendanceDsImpl(),
    AttendanceSignerDsImpl(),
    LocationDsImpl(),
  ),
);

final checkInUseCaseProvider = Provider(
      (ref) => CheckInUseCase(ref.watch(attendanceRepositoryProvider)),
);

final checkOutUseCaseProvider = Provider(
      (ref) => CheckOutUseCase(ref.watch(attendanceRepositoryProvider)),
);

final getMyAttendanceUseCaseProvider = Provider(
      (ref) => GetMyAttendanceUseCase(ref.watch(attendanceRepositoryProvider)),
);

final getMyAttendancesUseCaseProvider = Provider(
      (ref) => GetMyAttendancesUseCase(ref.watch(attendanceRepositoryProvider)),
);

final myAttendanceProvider = FutureProvider.autoDispose<List<AttendanceRecord>>(
      (ref) => ref.watch(getMyAttendanceUseCaseProvider)(),
);

class AttendanceController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> checkIn() => _run(ref.read(checkInUseCaseProvider).call);

  Future<bool> checkOut() => _run(ref.read(checkOutUseCaseProvider).call);

  Future<bool> _run(Future<void> Function() action) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    try {
      await action();
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    } finally {
      // Also after a failure: the server may have saved it
      ref.invalidate(myAttendanceProvider);
    }
  }
}

final attendanceControllerProvider =
AsyncNotifierProvider<AttendanceController, void>(
  AttendanceController.new,
);

typedef HistoryQuery = ({String? from, String? to});

final attendanceHistoryProvider = FutureProvider.autoDispose
    .family<List<AttendanceRecord>, HistoryQuery>(
      (ref, query) => ref.watch(getMyAttendancesUseCaseProvider)(
    from: query.from,
    to: query.to,
  ),
);