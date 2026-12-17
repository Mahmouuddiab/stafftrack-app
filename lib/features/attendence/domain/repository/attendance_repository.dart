abstract class AttendanceRepository {
  Future<void> checkIn();
  Future<void> checkOut();
}