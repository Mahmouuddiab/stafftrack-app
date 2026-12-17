import '../repository/attendance_repository.dart';

class CheckInUseCase {
  final AttendanceRepository _repository;
  const CheckInUseCase(this._repository);

  Future<void> call() => _repository.checkIn();
}

