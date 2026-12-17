import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/ds/device_ds.dart';
import '../../data/ds/device_key_ds.dart';
import '../../data/repository/device_repository_impl.dart';
import '../../domain/repository/device_repository.dart';
import '../../domain/usecase/register_device_usecase.dart';

final deviceRepositoryProvider = Provider<DeviceRepository>(
      (ref) => DeviceRepositoryImpl(DeviceDsImpl(), DeviceKeyDsImpl()),
);

final registerDeviceUseCaseProvider = Provider(
      (ref) => RegisterDeviceUseCase(ref.watch(deviceRepositoryProvider)),
);

class RegisterDeviceController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> register() async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    try {
      await ref.read(registerDeviceUseCaseProvider)();
      state = const AsyncData(null);
      return true;
    } catch (e, st) {
      state = AsyncError(e, st);
      return false;
    }
  }
}

final registerDeviceControllerProvider =
AsyncNotifierProvider<RegisterDeviceController, void>(
  RegisterDeviceController.new,
);
