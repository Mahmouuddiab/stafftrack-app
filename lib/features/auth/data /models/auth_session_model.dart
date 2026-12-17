import '../../domain/entities/auth_session.dart';
// If you moved Employee to its own file, uncomment this:
// import '../../domain/entities/employee.dart';

class AuthSessionModel extends AuthSession {
  const AuthSessionModel({
    required super.token,
    required super.expiresAtUtc,
    required super.mustChangePassword,
    required super.deviceRegistered,
    required super.employee,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final token = json['token'];
    final expires = json['expiresAtUtc'];
    final employee = json['employee'];

    if (token is! String || token.isEmpty) {
      throw FormatException('Missing token. Keys: ${json.keys.toList()}');
    }
    if (expires is! String) {
      throw FormatException('Missing expiresAtUtc. Keys: ${json.keys.toList()}');
    }
    if (employee is! Map) {
      throw FormatException('Missing employee. Keys: ${json.keys.toList()}');
    }

    return AuthSessionModel(
      token: token,
      expiresAtUtc: DateTime.parse(expires).toUtc(),
      mustChangePassword: json['mustChangePassword'] == true,
      deviceRegistered: json['deviceRegistered'] == true,
      employee: EmployeeModel.fromJson(Map<String, dynamic>.from(employee)),
    );
  }
}

class EmployeeModel extends Employee {
  const EmployeeModel({
    required super.id,
    required super.employeeNumber,
    required super.name,
    required super.role,
  });

  factory EmployeeModel.fromJson(Map<String, dynamic> json) => EmployeeModel(
    id: (json['id'] as num).toInt(),
    employeeNumber: json['employeeNumber']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    role: json['role']?.toString() ?? '',
  );
}