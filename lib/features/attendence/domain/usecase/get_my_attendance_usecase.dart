import '../entities/attendance_record.dart';
import '../repository/attendance_repository.dart';

class GetMyAttendanceUseCase {
  final AttendanceRepository _repository;
  const GetMyAttendanceUseCase(this._repository);

  Future<List<AttendanceRecord>> call() => _repository.getMyAttendance();
}
