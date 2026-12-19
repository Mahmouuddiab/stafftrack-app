import '../entities/daily_attendance.dart';
import '../repository/admin_repository.dart';

class GetDailyAttendanceUseCase {
  final AdminRepository _repository;
  const GetDailyAttendanceUseCase(this._repository);

  Future<DailyAttendance> call({String? date}) =>
      _repository.getDailyAttendance(date: date);
}
