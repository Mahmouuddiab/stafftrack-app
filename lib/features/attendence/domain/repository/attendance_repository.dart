import '../entities/attendance_record.dart';

abstract class AttendanceRepository {
  Future<List<AttendanceRecord>> getMyAttendance();
  Future<void> checkIn();
  Future<void> checkOut();
  Future<List<AttendanceRecord>> getMyAttendances({String? from, String? to});
}