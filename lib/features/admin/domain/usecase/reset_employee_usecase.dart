import '../repository/admin_repository.dart';

class ResetEmployeeUseCase {
  final AdminRepository _repository;
  const ResetEmployeeUseCase(this._repository);

  Future<String> call({required int id, String? newPassword}) =>
      _repository.resetEmployee(id: id, newPassword: newPassword);
}
