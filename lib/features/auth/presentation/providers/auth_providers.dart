import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:staff_track/features/auth/domain/usecase/change_password_usecase.dart';
import 'package:staff_track/features/auth/domain/usecase/login_usecase.dart';
import 'package:staff_track/features/auth/domain/usecase/logout_usecase.dart';
import '../../data /ds/auth_ds.dart';
import '../../data /ds/auth_local_ds.dart';
import '../../data /repository/auth_repository_impl.dart';
import '../../domain/entities/auth_session.dart';
import '../../domain/repository/auth_repository.dart';

final authDsProvider = Provider<AuthDs>((ref) => AuthDsImpl());

final authLocalDsProvider = Provider<AuthLocalDs>(
  (ref) => const AuthLocalDsImpl(FlutterSecureStorage()),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepositoryImpl(
    ref.watch(authDsProvider),
    ref.watch(authLocalDsProvider),
  ),
);

final loginUseCaseProvider = Provider(
  (ref) => LoginUseCase(ref.watch(authRepositoryProvider)),
);

final changePasswordUseCaseProvider = Provider(
  (ref) => ChangePasswordUseCase(ref.watch(authRepositoryProvider)),
);

class LoginController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<AuthSession?> login(String employeeNumber, String password) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    try {
      final session = await ref.read(loginUseCaseProvider)(
        employeeNumber: employeeNumber,
        password: password,
      );
      state = const AsyncData(null);
      return session;
    } catch (e, st) {
      state = AsyncError(e, st);
      return null;
    }
  }
}

final loginControllerProvider = AsyncNotifierProvider<LoginController, void>(
  LoginController.new,
);

class ChangePasswordController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> submit(String currentPassword, String newPassword) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    try {
      await ref.read(changePasswordUseCaseProvider)(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}

final changePasswordControllerProvider =
    AsyncNotifierProvider<ChangePasswordController, void>(
      ChangePasswordController.new,
    );

final logoutUseCaseProvider = Provider(
      (ref) => LogoutUseCase(ref.watch(authRepositoryProvider)),
);
