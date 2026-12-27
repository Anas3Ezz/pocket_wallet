import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/domain/repos/settings_repository.dart';

class GetLanguageUseCase {
  const GetLanguageUseCase(this._repository);

  final SettingsRepository _repository;

  Future<ApiResult<AppLanguage?>> call() => _repository.getLanguage();
}
