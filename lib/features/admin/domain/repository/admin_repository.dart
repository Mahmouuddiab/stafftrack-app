import '../entities/admin_employee.dart';

abstract class AdminRepository {
  Future<List<AdminEmployee>> getEmployees();

  Future<AdminEmployee> addEmployee({
    required String employeeNumber,
    required String name,
    required String password,
    required String role,
  });

  Future<AdminEmployee> updateEmployee({
    required int id,
    required String name,
    required bool isActive,
    required String role,
  });

  Future<String> resetEmployee({required int id, String? newPassword});
}