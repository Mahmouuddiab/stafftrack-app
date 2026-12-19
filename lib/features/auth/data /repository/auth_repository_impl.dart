import 'package:staff_track/features/auth/domain/repository/auth_repository.dart';
import '../../domain/entities/auth_session.dart';
import '../ds/auth_ds.dart';
import '../ds/auth_local_ds.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthDs _remote;
  final AuthLocalDs _local;
  const AuthRepositoryImpl(this._remote, this._local);

  @override
  Future<AuthSession> login({
    required String employeeNumber,
    required String password,
  }) async {
    final session = await _remote.login(
      employeeNumber: employeeNumber,
      password: password,
    );
    await _local.saveToken(session.token);
    return session;
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) =>
      _remote.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

  @override
  Future<void> logout() => _local.clear();
}
