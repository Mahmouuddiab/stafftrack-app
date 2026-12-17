import '../../domain/entities/auth_session.dart';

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
    if (token is! String || token.isEmpty) {
      throw const FormatException('Missing token in login response');
    }

    return AuthSessionModel(
      token: token,
      expiresAtUtc: DateTime.parse(json['expiresAtUtc'] as String).toUtc(),
      mustChangePassword: json['mustChangePassword'] as bool,
      deviceRegistered: json['deviceRegistered'] as bool,
      employee: EmployeeModel.fromJson(
        json['attendence'] as Map<String, dynamic>,
      ),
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
    id: json['id'] as int,
    employeeNumber: json['employeeNumber'] as String,
    name: json['name'] as String,
    role: json['role'] as String,
  );
}
