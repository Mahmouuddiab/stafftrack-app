import '../entities/admin_employee.dart';
import '../repository/admin_repository.dart';

class GetEmployeesUseCase {
  final AdminRepository _repository;
  const GetEmployeesUseCase(this._repository);

  Future<List<AdminEmployee>> call() => _repository.getEmployees();
}
