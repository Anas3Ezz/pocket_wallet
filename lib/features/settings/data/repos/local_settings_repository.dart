import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/domain/repos/settings_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalSettingsRepository implements SettingsRepository {
  const LocalSettingsRepository(this._preferences);

  static const _languageKey = 'language';

  final SharedPreferencesAsync _preferences;

  @override
  Future<ApiResult<AppLanguage?>> getLanguage() async {
    try {
      final saved = await _preferences.getString(_languageKey);
      return ApiSuccess(AppLanguage.values.asNameMap()[saved]);
    } on Exception {
      return const ApiFailure(UnknownFailure());
    }
  }

  @override
  Future<ApiResult<void>> saveLanguage(AppLanguage language) async {
    try {
      await _preferences.setString(_languageKey, language.name);
      return const ApiSuccess(null);
    } on Exception {
      return const ApiFailure(UnknownFailure());
    }
  }
}
