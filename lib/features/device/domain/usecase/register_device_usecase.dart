import '../repository/device_repository.dart';

class RegisterDeviceUseCase {
  final DeviceRepository _repository;
  const RegisterDeviceUseCase(this._repository);

  Future<void> call() => _repository.registerDevice();
}
