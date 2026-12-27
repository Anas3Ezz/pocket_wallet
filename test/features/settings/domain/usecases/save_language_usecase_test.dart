import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/domain/repos/settings_repository.dart';
import 'package:pocket_wallet/features/settings/domain/usecases/save_language_usecase.dart';

class _MockSettingsRepository extends Mock implements SettingsRepository;

void main() {
  test('SaveLanguageUseCase saves through the repository', () async {
    final repository = _MockSettingsRepository();
    const expected = ApiSuccess<void>(null);
    when(() => repository.saveLanguage(AppLanguage.ar))
        .thenAnswer((_) async => expected);

    final result = await SaveLanguageUseCase(repository)(AppLanguage.ar);

    expect(result, same(expected));
  });
}
