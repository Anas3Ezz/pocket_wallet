import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/send_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/send_code_usecase.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/login_cubit.dart';

class _MockSendCodeUseCase extends Mock implements SendCodeUseCase;

void main() {
  late _MockSendCodeUseCase sendCode;

  const input = '01012345678';
  const phone = '+201012345678';

  setUp(() {
    sendCode = _MockSendCodeUseCase();
  });

  group('LoginCubit', () {
    test('initial state is idle', () {
      expect(LoginCubit(sendCode).state, isA<LoginIdle>());
    });

    blocTest<LoginCubit, LoginState>(
      'emits invalid phone and sends nothing for an invalid number',
      build: () => LoginCubit(sendCode),
      act: (cubit) => cubit.sendCode('123'),
      expect: () => [isA<LoginInvalidPhone>()],
      verify: (_) => verifyNever(() => sendCode(any())),
    );

    blocTest<LoginCubit, LoginState>(
      'emits [sending, code sent] with the normalized number',
      setUp: () =>
          when(() => sendCode(phone))
              .thenAnswer((_) async => const ApiSuccess(SendCodeResult.sent)),
      build: () => LoginCubit(sendCode),
      act: (cubit) => cubit.sendCode(input),
      expect: () => [
        isA<LoginSending>(),
        isA<LoginCodeSent>().having((s) => s.phone, 'phone', phone),
      ],
    );

    blocTest<LoginCubit, LoginState>(
      'emits [sending, locked out] when the number is locked',
      setUp: () => when(() => sendCode(phone))
          .thenAnswer((_) async => const ApiSuccess(SendCodeResult.lockedOut)),
      build: () => LoginCubit(sendCode),
      act: (cubit) => cubit.sendCode(input),
      expect: () => [isA<LoginSending>(), isA<LoginLockedOut>()],
    );

    blocTest<LoginCubit, LoginState>(
      'emits [sending, error] when sending fails',
      setUp: () =>
          when(() => sendCode(phone))
              .thenAnswer((_) async => const ApiFailure(NetworkFailure())),
      build: () => LoginCubit(sendCode),
      act: (cubit) => cubit.sendCode(input),
      expect: () => [
        isA<LoginSending>(),
        isA<LoginError>().having(
          (s) => s.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      ],
    );
  });
}
