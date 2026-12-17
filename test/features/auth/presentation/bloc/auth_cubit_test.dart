import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/features/auth/domain/entities/auth_status.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';

void main() {
  group('AuthCubit', () {
    test('initial state is unauthenticated', () {
      expect(AuthCubit().state, AuthStatus.unauthenticated);
    });

    blocTest<AuthCubit, AuthStatus>(
      'emits pinRequired when the code is verified and there is no PIN',
      build: AuthCubit.new,
      act: (cubit) => cubit.codeVerified(hasPin: false),
      expect: () => [AuthStatus.pinRequired],
    );

    blocTest<AuthCubit, AuthStatus>(
      'emits authenticated when the code is verified and a PIN exists',
      build: AuthCubit.new,
      act: (cubit) => cubit.codeVerified(hasPin: true),
      expect: () => [AuthStatus.authenticated],
    );

    blocTest<AuthCubit, AuthStatus>(
      'emits authenticated when the PIN is saved',
      build: AuthCubit.new,
      seed: () => AuthStatus.pinRequired,
      act: (cubit) => cubit.pinSaved(),
      expect: () => [AuthStatus.authenticated],
    );

    blocTest<AuthCubit, AuthStatus>(
      'emits unauthenticated on logout',
      build: AuthCubit.new,
      seed: () => AuthStatus.authenticated,
      act: (cubit) => cubit.logout(),
      expect: () => [AuthStatus.unauthenticated],
    );
  });
}
