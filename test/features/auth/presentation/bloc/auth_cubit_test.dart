import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/auth_status.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/logout_usecase.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';

class _MockCheckSessionUseCase extends Mock implements CheckSessionUseCase;

class _MockLogoutUseCase extends Mock implements LogoutUseCase;

void main() {
  late _MockCheckSessionUseCase checkSession;
  late _MockLogoutUseCase logout;

  setUp(() {
    checkSession = _MockCheckSessionUseCase();
    logout = _MockLogoutUseCase();
  });

  AuthCubit build() => AuthCubit(checkSession, logout);

  group('AuthCubit', () {
    test('initial state is unauthenticated', () {
      expect(build().state, AuthStatus.unauthenticated);
    });

    blocTest<AuthCubit, AuthStatus>(
      'emits authenticated when a session is saved',
      setUp: () =>
          when(() => checkSession())
              .thenAnswer((_) async => const ApiSuccess(true)),
      build: build,
      act: (cubit) => cubit.checkSession(),
      expect: () => [AuthStatus.authenticated],
    );

    blocTest<AuthCubit, AuthStatus>(
      'stays unauthenticated without a saved session',
      setUp: () =>
          when(() => checkSession())
              .thenAnswer((_) async => const ApiSuccess(false)),
      build: build,
      act: (cubit) => cubit.checkSession(),
      expect: () => <AuthStatus>[],
    );

    blocTest<AuthCubit, AuthStatus>(
      'stays unauthenticated when the session cannot be read',
      setUp: () =>
          when(() => checkSession())
              .thenAnswer((_) async => const ApiFailure(UnknownFailure())),
      build: build,
      act: (cubit) => cubit.checkSession(),
      expect: () => <AuthStatus>[],
    );

    blocTest<AuthCubit, AuthStatus>(
      'emits pinRequired when the code is verified and there is no PIN',
      build: build,
      act: (cubit) => cubit.codeVerified(hasPin: false),
      expect: () => [AuthStatus.pinRequired],
    );

    blocTest<AuthCubit, AuthStatus>(
      'emits authenticated when the code is verified and a PIN exists',
      build: build,
      act: (cubit) => cubit.codeVerified(hasPin: true),
      expect: () => [AuthStatus.authenticated],
    );

    blocTest<AuthCubit, AuthStatus>(
      'emits authenticated when the PIN is saved',
      build: build,
      seed: () => AuthStatus.pinRequired,
      act: (cubit) => cubit.pinSaved(),
      expect: () => [AuthStatus.authenticated],
    );

    blocTest<AuthCubit, AuthStatus>(
      'ends the session and emits unauthenticated on logout',
      setUp: () =>
          when(() => logout()).thenAnswer((_) async => const ApiSuccess(null)),
      build: build,
      seed: () => AuthStatus.authenticated,
      act: (cubit) => cubit.logout(),
      expect: () => [AuthStatus.unauthenticated],
      verify: (_) => verify(() => logout()).called(1),
    );

    blocTest<AuthCubit, AuthStatus>(
      'stays authenticated when logout fails',
      setUp: () =>
          when(() => logout())
              .thenAnswer((_) async => const ApiFailure(UnknownFailure())),
      build: build,
      seed: () => AuthStatus.authenticated,
      act: (cubit) async => expect(await cubit.logout(), isFalse),
      expect: () => <AuthStatus>[],
    );
  });
}
