import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/domain/usecases/get_language_usecase.dart';
import 'package:pocket_wallet/features/settings/domain/usecases/save_language_usecase.dart';
import 'package:pocket_wallet/features/settings/presentation/bloc/locale_cubit.dart';

class _MockGetLanguage extends Mock implements GetLanguageUseCase;

class _MockSaveLanguage extends Mock implements SaveLanguageUseCase;

void main() {
  late _MockGetLanguage getLanguage;
  late _MockSaveLanguage saveLanguage;

  setUp(() {
    getLanguage = _MockGetLanguage();
    saveLanguage = _MockSaveLanguage();
  });

  LocaleCubit build() => LocaleCubit(getLanguage, saveLanguage);

  TypeMatcher<LocaleState> stateWith(AppLanguage language, Object? failure) =>
      isA<LocaleState>()
          .having((state) => state.language, 'language', language)
          .having((state) => state.failure, 'failure', failure);

  group('LocaleCubit', () {
    test('starts without a language', () {
      expect(build().state.language, isNull);
    });

    blocTest<LocaleCubit, LocaleState>(
      'emits the saved language',
      setUp: () => when(
        () => getLanguage(),
      ).thenAnswer((_) async => const ApiSuccess<AppLanguage?>(AppLanguage.ar)),
      build: build,
      act: (cubit) => cubit.loadLanguage(),
      expect: () => [stateWith(AppLanguage.ar, isNull)],
    );

    blocTest<LocaleCubit, LocaleState>(
      'emits nothing when no language is saved',
      setUp: () =>
          when(() => getLanguage())
              .thenAnswer((_) async => const ApiSuccess<AppLanguage?>(null)),
      build: build,
      act: (cubit) => cubit.loadLanguage(),
      expect: () => <LocaleState>[],
    );

    blocTest<LocaleCubit, LocaleState>(
      'emits nothing when the saved language cannot be read',
      setUp: () =>
          when(() => getLanguage())
              .thenAnswer((_) async => const ApiFailure(UnknownFailure())),
      build: build,
      act: (cubit) => cubit.loadLanguage(),
      expect: () => <LocaleState>[],
    );

    blocTest<LocaleCubit, LocaleState>(
      'changes and saves the language',
      setUp: () =>
          when(() => saveLanguage(AppLanguage.ar))
              .thenAnswer((_) async => const ApiSuccess<void>(null)),
      build: build,
      act: (cubit) => cubit.changeLanguage(AppLanguage.ar),
      expect: () => [stateWith(AppLanguage.ar, isNull)],
      verify: (_) => verify(() => saveLanguage(AppLanguage.ar)).called(1),
    );

    blocTest<LocaleCubit, LocaleState>(
      'keeps the new language and emits the failure when saving fails',
      setUp: () =>
          when(() => saveLanguage(AppLanguage.ar))
              .thenAnswer((_) async => const ApiFailure(UnknownFailure())),
      build: build,
      act: (cubit) => cubit.changeLanguage(AppLanguage.ar),
      expect: () => [
        stateWith(AppLanguage.ar, isNull),
        stateWith(AppLanguage.ar, isA<UnknownFailure>()),
      ],
    );
  });
}
