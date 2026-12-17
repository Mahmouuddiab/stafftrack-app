class AdminEmployee {
  final int id;
  final String employeeNumber;
  final String name;
  final String role;
  final bool isActive;
  final bool deviceRegistered;
  final bool mustChangePassword;

  const AdminEmployee({
    required this.id,
    required this.employeeNumber,
    required this.name,
    required this.role,
    required this.isActive,
    required this.deviceRegistered,
    required this.mustChangePassword,
  });

  bool get isAdmin => role.toLowerCase() == 'admin';
}
