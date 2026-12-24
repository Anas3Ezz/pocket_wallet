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

TypeMatcher<AuthState> _state(AuthStatus status) =>
    isA<AuthState>().having((s) => s.status, 'status', status);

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
      expect(build().state, _state(AuthStatus.unauthenticated));
    });

    blocTest<AuthCubit, AuthState>(
      'emits authenticated when a session is saved',
      setUp: () =>
          when(() => checkSession())
              .thenAnswer((_) async => const ApiSuccess(true)),
      build: build,
      act: (cubit) => cubit.checkSession(),
      expect: () => [_state(AuthStatus.authenticated)],
    );

    blocTest<AuthCubit, AuthState>(
      'stays unauthenticated without a saved session',
      setUp: () =>
          when(() => checkSession())
              .thenAnswer((_) async => const ApiSuccess(false)),
      build: build,
      act: (cubit) => cubit.checkSession(),
      expect: () => <AuthState>[],
    );

    blocTest<AuthCubit, AuthState>(
      'stays unauthenticated when the session cannot be read',
      setUp: () =>
          when(() => checkSession())
              .thenAnswer((_) async => const ApiFailure(UnknownFailure())),
      build: build,
      act: (cubit) => cubit.checkSession(),
      expect: () => <AuthState>[],
    );

    blocTest<AuthCubit, AuthState>(
      'emits pinRequired when the code is verified and there is no PIN',
      build: build,
      act: (cubit) => cubit.codeVerified(hasPin: false),
      expect: () => [_state(AuthStatus.pinRequired)],
    );

    blocTest<AuthCubit, AuthState>(
      'emits authenticated when the code is verified and a PIN exists',
      build: build,
      act: (cubit) => cubit.codeVerified(hasPin: true),
      expect: () => [_state(AuthStatus.authenticated)],
    );

    blocTest<AuthCubit, AuthState>(
      'emits authenticated when the PIN is saved',
      build: build,
      seed: () => const AuthState(status: AuthStatus.pinRequired),
      act: (cubit) => cubit.pinSaved(),
      expect: () => [_state(AuthStatus.authenticated)],
    );

    blocTest<AuthCubit, AuthState>(
      'ends the session and emits unauthenticated on logout',
      setUp: () =>
          when(() => logout()).thenAnswer((_) async => const ApiSuccess(null)),
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated),
      act: (cubit) => cubit.logout(),
      expect: () => [
        _state(AuthStatus.unauthenticated)
            .having((s) => s.failure, 'failure', isNull),
      ],
      verify: (_) => verify(() => logout()).called(1),
    );

    blocTest<AuthCubit, AuthState>(
      'stays authenticated with the failure when logout fails',
      setUp: () =>
          when(() => logout())
              .thenAnswer((_) async => const ApiFailure(UnknownFailure())),
      build: build,
      seed: () => const AuthState(status: AuthStatus.authenticated),
      act: (cubit) => cubit.logout(),
      expect: () => [
        _state(AuthStatus.authenticated)
            .having((s) => s.failure, 'failure', isA<UnknownFailure>()),
      ],
    );
  });
}
