import '../entities/admin_employee.dart';
import '../repository/admin_repository.dart';

class UpdateEmployeeUseCase {
  final AdminRepository _repository;
  const UpdateEmployeeUseCase(this._repository);

  Future<AdminEmployee> call({
    required int id,
    required String name,
    required bool isActive,
    required String role,
  }) =>
      _repository.updateEmployee(
        id: id,
        name: name,
        isActive: isActive,
        role: role,
      );
}
