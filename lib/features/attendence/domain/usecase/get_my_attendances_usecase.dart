import '../entities/attendance_record.dart';
import '../repository/attendance_repository.dart';

class GetMyAttendancesUseCase {
  final AttendanceRepository _repository;
  const GetMyAttendancesUseCase(this._repository);

  Future<List<AttendanceRecord>> call({String? from, String? to}) =>
      _repository.getMyAttendances(from: from, to: to);
}