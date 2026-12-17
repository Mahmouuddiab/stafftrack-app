import '../repository/attendance_repository.dart';

class CheckOutUseCase {
  final AttendanceRepository _repository;
  const CheckOutUseCase(this._repository);

  Future<void> call() => _repository.checkOut();
}
