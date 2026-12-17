import '../../domain/entities/admin_employee.dart';
import '../../domain/repository/admin_repository.dart';
import '../ds/admin_ds.dart';

class AdminRepositoryImpl implements AdminRepository {
  final AdminDs _remote;
  const AdminRepositoryImpl(this._remote);

  @override
  Future<List<AdminEmployee>> getEmployees() => _remote.getEmployees();

  @override
  Future<AdminEmployee> addEmployee({
    required String employeeNumber,
    required String name,
    required String password,
    required String role,
  }) =>
      _remote.addEmployee(
        employeeNumber: employeeNumber,
        name: name,
        password: password,
        role: role,
      );

  @override
  Future<AdminEmployee> updateEmployee({
    required int id,
    required String name,
    required bool isActive,
    required String role,
  }) =>
      _remote.updateEmployee(
        id: id,
        name: name,
        isActive: isActive,
        role: role,
      );

  @override
  Future<String> resetEmployee({required int id, String? newPassword}) =>
      _remote.resetEmployee(id: id, newPassword: newPassword);
}