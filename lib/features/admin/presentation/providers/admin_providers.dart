import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:staff_track/features/admin/domain/usecase/reset_employee_usecase.dart';
import '../../data/ds/admin_ds.dart';
import '../../data/repository/admin_repository_impl.dart';
import '../../domain/entities/admin_employee.dart';
import '../../domain/repository/admin_repository.dart';
import '../../domain/usecase/add_employee_usecase.dart';
import '../../domain/usecase/get_employees_usecase.dart';
import '../../domain/usecase/update_employee_usecase.dart';

final adminRepositoryProvider = Provider<AdminRepository>(
      (ref) => AdminRepositoryImpl(AdminDsImpl()),
);

final getEmployeesUseCaseProvider = Provider(
      (ref) => GetEmployeesUseCase(ref.watch(adminRepositoryProvider)),
);

final addEmployeeUseCaseProvider = Provider(
      (ref) => AddEmployeeUseCase(ref.watch(adminRepositoryProvider)),
);

final updateEmployeeUseCaseProvider = Provider(
      (ref) => UpdateEmployeeUseCase(ref.watch(adminRepositoryProvider)),
);

final employeesProvider = FutureProvider.autoDispose<List<AdminEmployee>>(
      (ref) => ref.watch(getEmployeesUseCaseProvider)(),
);

class AddEmployeeController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<AdminEmployee?> add({
    required String employeeNumber,
    required String name,
    required String password,
    required String role,
  }) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    try {
      final employee = await ref.read(addEmployeeUseCaseProvider)(
        employeeNumber: employeeNumber,
        name: name,
        password: password,
        role: role,
      );
      ref.invalidate(employeesProvider);
      state = const AsyncData(null);
      return employee;
    } catch (e, st) {
      state = AsyncError(e, st);
      return null;
    }
  }
}

final addEmployeeControllerProvider =
AsyncNotifierProvider<AddEmployeeController, void>(
  AddEmployeeController.new,
);

class UpdateEmployeeController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> save({
    required int id,
    required String name,
    required bool isActive,
    required String role,
  }) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    try {
      await ref.read(updateEmployeeUseCaseProvider)(
        id: id,
        name: name,
        isActive: isActive,
        role: role,
      );
      ref.invalidate(employeesProvider);
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}

final updateEmployeeControllerProvider =
AsyncNotifierProvider<UpdateEmployeeController, void>(
  UpdateEmployeeController.new,
);

final resetEmployeeUseCaseProvider = Provider(
      (ref) => ResetEmployeeUseCase(ref.watch(adminRepositoryProvider)),
);

class ResetEmployeeController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<String?> reset({required int id, String? newPassword}) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    try {
      final password = await ref.read(resetEmployeeUseCaseProvider)(
        id: id,
        newPassword: newPassword,
      );
      ref.invalidate(employeesProvider);
      state = const AsyncData(null);
      return password;
    } catch (e, st) {
      state = AsyncError(e, st);
      return null;
    }
  }
}

final resetEmployeeControllerProvider =
AsyncNotifierProvider<ResetEmployeeController, void>(
  ResetEmployeeController.new,
);