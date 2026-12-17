import '../entities/admin_employee.dart';
import '../repository/admin_repository.dart';

class AddEmployeeUseCase {
  final AdminRepository _repository;
  const AddEmployeeUseCase(this._repository);

  Future<AdminEmployee> call({
    required String employeeNumber,
    required String name,
    required String password,
    required String role,
  }) =>
      _repository.addEmployee(
        employeeNumber: employeeNumber,
        name: name,
        password: password,
        role: role,
      );
}
