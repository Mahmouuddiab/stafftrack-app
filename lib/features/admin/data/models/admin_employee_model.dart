import '../../domain/entities/admin_employee.dart';

class AdminEmployeeModel extends AdminEmployee {
  const AdminEmployeeModel({
    required super.id,
    required super.employeeNumber,
    required super.name,
    required super.role,
    required super.isActive,
    required super.deviceRegistered,
    required super.mustChangePassword,
  });

  factory AdminEmployeeModel.fromJson(Map<String, dynamic> json) =>
      AdminEmployeeModel(
        id: (json['id'] as num).toInt(),
        employeeNumber: json['employeeNumber']?.toString() ?? '',
        name: json['name']?.toString() ?? '',
        role: json['role']?.toString() ?? '',
        isActive: json['isActive'] == true,
        deviceRegistered: json['deviceRegistered'] == true,
        mustChangePassword: json['mustChangePassword'] == true,
      );
}
