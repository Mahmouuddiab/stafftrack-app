import '../entities/auth_session.dart';

abstract class AuthRepository {
  Future<AuthSession> login({
    required String employeeNumber,
    required String password,
  });

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> logout();
}
