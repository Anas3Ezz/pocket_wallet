import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/send_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/verify_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/send_code_usecase.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/verify_code_usecase.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/otp_cubit.dart';

class _MockVerifyCodeUseCase extends Mock implements VerifyCodeUseCase;

class _MockSendCodeUseCase extends Mock implements SendCodeUseCase;

TypeMatcher<OtpState> _state(
  OtpStatus status, {
  int resendsLeft = OtpCubit.maxResends,
}) => isA<OtpState>()
    .having((s) => s.status, 'status', status)
    .having((s) => s.resendsLeft, 'resendsLeft', resendsLeft);

void main() {
  late _MockVerifyCodeUseCase verifyCode;
  late _MockSendCodeUseCase sendCode;

  const phone = '+201012345678';
  const code = '123456';

  setUp(() {
    verifyCode = _MockVerifyCodeUseCase();
    sendCode = _MockSendCodeUseCase();
  });

  OtpCubit build() => OtpCubit(verifyCode, sendCode);

  void verifyReturns(ApiResult<VerifyCodeResult> result) =>
      when(() => verifyCode(phone: phone, code: code))
          .thenAnswer((_) async => result);

  void sendReturns(ApiResult<SendCodeResult> result) =>
      when(() => sendCode(phone)).thenAnswer((_) async => result);

  group('OtpCubit', () {
    test('starts idle with 3 resends', () {
      expect(build().state, _state(OtpStatus.idle));
    });

    group('verify', () {
      blocTest<OtpCubit, OtpState>(
        'emits pinRequired for a correct code without a PIN',
        setUp: () =>
            verifyReturns(const ApiSuccess(VerifyCodeResult.pinRequired)),
        build: build,
        act: (cubit) => cubit.verify(phone: phone, code: code),
        expect: () => [
          _state(OtpStatus.loading),
          _state(OtpStatus.pinRequired),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'emits authenticated for a correct code with a PIN',
        setUp: () =>
            verifyReturns(const ApiSuccess(VerifyCodeResult.authenticated)),
        build: build,
        act: (cubit) => cubit.verify(phone: phone, code: code),
        expect: () => [
          _state(OtpStatus.loading),
          _state(OtpStatus.authenticated),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'emits wrongCode for a wrong code',
        setUp: () =>
            verifyReturns(const ApiSuccess(VerifyCodeResult.wrongCode)),
        build: build,
        act: (cubit) => cubit.verify(phone: phone, code: code),
        expect: () => [_state(OtpStatus.loading), _state(OtpStatus.wrongCode)],
      );

      blocTest<OtpCubit, OtpState>(
        'emits expired when resends are left',
        setUp: () => verifyReturns(const ApiSuccess(VerifyCodeResult.expired)),
        build: build,
        act: (cubit) => cubit.verify(phone: phone, code: code),
        expect: () => [_state(OtpStatus.loading), _state(OtpStatus.expired)],
      );

      blocTest<OtpCubit, OtpState>(
        'emits lockedOut when the last code expires',
        setUp: () => verifyReturns(const ApiSuccess(VerifyCodeResult.expired)),
        build: build,
        seed: () => const OtpState(resendsLeft: 0),
        act: (cubit) => cubit.verify(phone: phone, code: code),
        expect: () => [
          _state(OtpStatus.loading, resendsLeft: 0),
          _state(OtpStatus.lockedOut, resendsLeft: 0),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'emits tooManyTries when resends are left',
        setUp: () =>
            verifyReturns(const ApiSuccess(VerifyCodeResult.tooManyTries)),
        build: build,
        act: (cubit) => cubit.verify(phone: phone, code: code),
        expect: () => [
          _state(OtpStatus.loading),
          _state(OtpStatus.tooManyTries),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'emits lockedOut when the last code gets too many tries',
        setUp: () =>
            verifyReturns(const ApiSuccess(VerifyCodeResult.tooManyTries)),
        build: build,
        seed: () => const OtpState(resendsLeft: 0),
        act: (cubit) => cubit.verify(phone: phone, code: code),
        expect: () => [
          _state(OtpStatus.loading, resendsLeft: 0),
          _state(OtpStatus.lockedOut, resendsLeft: 0),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'emits error with the failure when verifying fails',
        setUp: () => verifyReturns(const ApiFailure(NetworkFailure())),
        build: build,
        act: (cubit) => cubit.verify(phone: phone, code: code),
        expect: () => [
          _state(OtpStatus.loading),
          _state(OtpStatus.error)
              .having((s) => s.failure, 'failure', isA<NetworkFailure>()),
        ],
      );
    });

    group('codeExpired', () {
      blocTest<OtpCubit, OtpState>(
        'emits expired when resends are left',
        build: build,
        act: (cubit) => cubit.codeExpired(),
        expect: () => [_state(OtpStatus.expired)],
      );

      blocTest<OtpCubit, OtpState>(
        'emits lockedOut when the last code expires',
        build: build,
        seed: () => const OtpState(resendsLeft: 0),
        act: (cubit) => cubit.codeExpired(),
        expect: () => [_state(OtpStatus.lockedOut, resendsLeft: 0)],
      );
    });

    group('resend', () {
      blocTest<OtpCubit, OtpState>(
        'emits codeResent and uses one resend',
        setUp: () => sendReturns(const ApiSuccess(SendCodeResult.sent)),
        build: build,
        act: (cubit) => cubit.resend(phone),
        expect: () => [
          _state(OtpStatus.loading),
          _state(OtpStatus.codeResent, resendsLeft: 2),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'emits lockedOut when the number is locked',
        setUp: () => sendReturns(const ApiSuccess(SendCodeResult.lockedOut)),
        build: build,
        act: (cubit) => cubit.resend(phone),
        expect: () => [_state(OtpStatus.loading), _state(OtpStatus.lockedOut)],
      );

      blocTest<OtpCubit, OtpState>(
        'keeps the resends when resending fails',
        setUp: () => sendReturns(const ApiFailure(ServerFailure())),
        build: build,
        act: (cubit) => cubit.resend(phone),
        expect: () => [_state(OtpStatus.loading), _state(OtpStatus.error)],
      );
    });
  });
}
