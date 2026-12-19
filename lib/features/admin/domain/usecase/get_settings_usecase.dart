import '../entities/work_settings.dart';
import '../repository/admin_repository.dart';

class GetSettingsUseCase {
  final AdminRepository _repository;
  const GetSettingsUseCase(this._repository);

  Future<WorkSettings> call() => _repository.getSettings();
}
