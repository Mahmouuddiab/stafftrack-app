import 'package:staff_track/features/auth/domain/repository/auth_repository.dart';
import '../entities/auth_session.dart';

class LoginUseCase {
  final AuthRepository _repository;
  const LoginUseCase(this._repository);

  Future<AuthSession> call({
    required String employeeNumber,
    required String password,
  }) =>
      _repository.login(employeeNumber: employeeNumber, password: password);
}
