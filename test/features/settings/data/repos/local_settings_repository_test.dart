import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/settings/data/repos/local_settings_repository.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPreferences extends Mock implements SharedPreferencesAsync;

void main() {
  late _MockPreferences preferences;
  late LocalSettingsRepository repository;

  setUp(() {
    preferences = _MockPreferences();
    repository = LocalSettingsRepository(preferences);
  });

  group('LocalSettingsRepository', () {
    test('returns the saved language', () async {
      when(() => preferences.getString('language'))
          .thenAnswer((_) async => 'ar');

      final result = await repository.getLanguage();

      expect((result as ApiSuccess<AppLanguage?>).data, AppLanguage.ar);
    });

    test('returns no language when nothing is saved', () async {
      when(() => preferences.getString('language'))
          .thenAnswer((_) async => null);

      final result = await repository.getLanguage();

      expect((result as ApiSuccess<AppLanguage?>).data, isNull);
    });

    test('returns no language for an unknown saved value', () async {
      when(() => preferences.getString('language'))
          .thenAnswer((_) async => 'es');

      final result = await repository.getLanguage();

      expect((result as ApiSuccess<AppLanguage?>).data, isNull);
    });

    test('returns an unknown failure when reading fails', () async {
      when(() => preferences.getString('language')).thenThrow(Exception());

      final result = await repository.getLanguage();

      expect(
        (result as ApiFailure<AppLanguage?>).failure,
        isA<UnknownFailure>(),
      );
    });

    test('saves the language', () async {
      when(() => preferences.setString('language', 'ar'))
          .thenAnswer((_) async {});

      final result = await repository.saveLanguage(AppLanguage.ar);

      expect(result, isA<ApiSuccess<void>>());
      verify(() => preferences.setString('language', 'ar')).called(1);
    });

    test('returns an unknown failure when saving fails', () async {
      when(() => preferences.setString('language', 'ar'))
          .thenThrow(Exception());

      final result = await repository.saveLanguage(AppLanguage.ar);

      expect((result as ApiFailure<void>).failure, isA<UnknownFailure>());
    });
  });
}
