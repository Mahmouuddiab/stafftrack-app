abstract final class ApiConstant {
  static const String baseUrl = 'https://stafftrack.runasp.net/api/v1';

  // ───────────── Auth ─────────────
  static const String _auth = '/auth';

  /// POST: log in with attendence number and password
  static const String login = '$_auth/login';

  /// POST: set own password (first login or after an admin reset)
  static const String changePassword = '$_auth/change-password';

  // ───────────── Devices ─────────────
  static const String _devices = '/devices';

  /// POST: bind the phone and save its public key
  static const String registerDevice = '$_devices/register';

  // ───────────── Attendance ─────────────
  static const String _attendance = '/attendance';

  /// POST: get a one-time code to sign
  static const String attendanceChallenge = '$_attendance/challenge';

  /// POST: record arrival
  static const String checkIn = '$_attendance/check-in';

  /// POST: record leaving
  static const String checkOut = '$_attendance/check-out';

  /// GET: attendence's own history
  static const String myAttendance = '$_attendance/me';

  // ───────────── Admin ─────────────
  static const String _admin = '/admin';

  /// GET: list employees | POST: add attendence
  static const String adminEmployees = '$_admin/employees';

  /// PUT: edit or deactivate attendence
  static String adminEmployeeById(Object id) =>
      '$adminEmployees/${Uri.encodeComponent(id.toString())}';

  /// POST: reset attendence's password and phone
  static String adminResetEmployee(Object id) =>
      '${adminEmployeeById(id)}/reset';

  /// GET: who came, who is late and who is absent, by date
  static const String adminAttendance = '$_admin/attendance';

  /// GET: read settings | PUT: update work hours, grace minutes, location/radius
  static const String adminSettings = '$_admin/settings';
}