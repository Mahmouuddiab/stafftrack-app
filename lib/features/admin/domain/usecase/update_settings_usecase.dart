import '../entities/work_settings.dart';
import '../repository/admin_repository.dart';

class UpdateSettingsUseCase {
  final AdminRepository _repository;
  const UpdateSettingsUseCase(this._repository);

  Future<void> call(WorkSettings settings) =>
      _repository.updateSettings(settings);
}
