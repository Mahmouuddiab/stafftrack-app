class AuthSession {
  final String token;
  final DateTime expiresAtUtc;
  final bool mustChangePassword;
  final bool deviceRegistered;
  final Employee employee;

  const AuthSession({
    required this.token,
    required this.expiresAtUtc,
    required this.mustChangePassword,
    required this.deviceRegistered,
    required this.employee,
  });

  bool get isExpired => !DateTime.now().toUtc().isBefore(expiresAtUtc);
}

class Employee {
  final int id;
  final String employeeNumber;
  final String name;
  final String role;

  const Employee({
    required this.id,
    required this.employeeNumber,
    required this.name,
    required this.role,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';
}
