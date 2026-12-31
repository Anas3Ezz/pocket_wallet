import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/profile/domain/entities/profile.dart';
import 'package:pocket_wallet/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:pocket_wallet/features/profile/domain/usecases/save_name_usecase.dart';
import 'package:pocket_wallet/features/profile/presentation/bloc/profile_cubit.dart';

class _MockGetProfileUseCase extends Mock implements GetProfileUseCase;

class _MockSaveNameUseCase extends Mock implements SaveNameUseCase;

void main() {
  late _MockGetProfileUseCase getProfile;
  late _MockSaveNameUseCase saveName;

  const anas = Profile(name: 'Anas', phone: '+201012345678');
  const sara = Profile(name: 'Sara', phone: '+201012345678');

  setUp(() {
    getProfile = _MockGetProfileUseCase();
    saveName = _MockSaveNameUseCase();
  });

  ProfileCubit build() => ProfileCubit(getProfile, saveName);

  TypeMatcher<ProfileLoaded> loaded(
    Profile profile, {
    bool saveFailed = false,
  }) => isA<ProfileLoaded>()
      .having((s) => s.profile, 'profile', profile)
      .having((s) => s.saveFailed, 'saveFailed', saveFailed);

  group('ProfileCubit', () {
    test('initial state is loading', () {
      expect(build().state, isA<ProfileLoading>());
    });

    blocTest<ProfileCubit, ProfileState>(
      'emits the profile when it loads',
      setUp: () =>
          when(() => getProfile())
              .thenAnswer((_) async => const ApiSuccess(anas)),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [isA<ProfileLoading>(), loaded(anas)],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits the failure when loading fails',
      setUp: () =>
          when(() => getProfile())
              .thenAnswer((_) async => const ApiFailure(UnknownFailure())),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [isA<ProfileLoading>(), isA<ProfileError>()],
    );

    blocTest<ProfileCubit, ProfileState>(
      'emits the new name when it is saved',
      setUp: () =>
          when(() => saveName('Sara'))
              .thenAnswer((_) async => const ApiSuccess(sara)),
      build: build,
      seed: () => const ProfileLoaded(anas),
      act: (cubit) => cubit.saveName('Sara'),
      expect: () => [loaded(sara)],
    );

    blocTest<ProfileCubit, ProfileState>(
      'keeps the old name when saving fails',
      setUp: () =>
          when(() => saveName('Sara'))
              .thenAnswer((_) async => const ApiFailure(UnknownFailure())),
      build: build,
      seed: () => const ProfileLoaded(anas),
      act: (cubit) => cubit.saveName('Sara'),
      expect: () => [loaded(anas, saveFailed: true)],
    );

    blocTest<ProfileCubit, ProfileState>(
      'does not save before the profile is loaded',
      build: build,
      act: (cubit) => cubit.saveName('Sara'),
      verify: (_) => verifyNever(() => saveName(any())),
    );

    test('does not emit after it is closed while loading', () async {
      final result = Completer<ApiResult<Profile>>();
      when(() => getProfile()).thenAnswer((_) => result.future);
      final cubit = build();

      final loading = cubit.load();
      await cubit.close();
      result.complete(const ApiSuccess(anas));

      await expectLater(loading, completes);
      expect(cubit.state, isA<ProfileLoading>());
    });

    test('does not emit after it is closed while saving', () async {
      final result = Completer<ApiResult<Profile>>();
      when(() => getProfile()).thenAnswer((_) async => const ApiSuccess(anas));
      when(() => saveName('Sara')).thenAnswer((_) => result.future);
      final cubit = build();
      await cubit.load();

      final saving = cubit.saveName('Sara');
      await cubit.close();
      result.complete(const ApiSuccess(sara));

      await expectLater(saving, completes);
      expect(cubit.state, loaded(anas));
    });
  });
}
