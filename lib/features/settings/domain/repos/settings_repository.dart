import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';

abstract interface class SettingsRepository {
  Future<ApiResult<AppLanguage?>> getLanguage();

  Future<ApiResult<void>> saveLanguage(AppLanguage language);
}
