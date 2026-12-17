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

    group('tick', () {
      blocTest<OtpCubit, OtpState>(
        'counts one second',
        build: build,
        act: (cubit) => cubit.tick(),
        expect: () => [
          _state(OtpStatus.idle)
              .having((s) => s.secondsSinceSent, 'secondsSinceSent', 1),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'emits expired when the code lifetime ends',
        build: build,
        seed: () => const OtpState(secondsSinceSent: 119),
        act: (cubit) => cubit.tick(),
        expect: () => [
          _state(OtpStatus.idle),
          _state(OtpStatus.expired)
              .having((s) => s.secondsSinceSent, 'secondsSinceSent', 120),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'does not expire again after the lifetime',
        build: build,
        seed: () =>
            const OtpState(status: OtpStatus.expired, secondsSinceSent: 120),
        act: (cubit) => cubit.tick(),
        expect: () => [
          _state(OtpStatus.expired)
              .having((s) => s.secondsSinceSent, 'secondsSinceSent', 121),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'emits lockedOut when the last code lifetime ends',
        build: build,
        seed: () => const OtpState(resendsLeft: 0, secondsSinceSent: 119),
        act: (cubit) => cubit.tick(),
        expect: () => [
          _state(OtpStatus.idle, resendsLeft: 0),
          _state(OtpStatus.lockedOut, resendsLeft: 0),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'keeps the error while counting',
        build: build,
        seed: () =>
            const OtpState(status: OtpStatus.error, failure: NetworkFailure()),
        act: (cubit) => cubit.tick(),
        expect: () => [
          _state(OtpStatus.error)
              .having((s) => s.failure, 'failure', isA<NetworkFailure>()),
        ],
      );
    });

    group('countdown', () {
      test('expiresIn counts down from the code lifetime', () {
        expect(const OtpState(secondsSinceSent: 1).expiresIn, 119);
      });

      test('cannot resend before 60 seconds', () {
        expect(const OtpState(secondsSinceSent: 59).canResend, isFalse);
      });

      test('can resend after 60 seconds', () {
        expect(const OtpState(secondsSinceSent: 60).canResend, isTrue);
      });

      test('cannot resend when no resends are left', () {
        expect(
          const OtpState(resendsLeft: 0, secondsSinceSent: 60).canResend,
          isFalse,
        );
      });

      test('cannot resend while loading', () {
        expect(
          const OtpState(
            status: OtpStatus.loading,
            secondsSinceSent: 60,
          ).canResend,
          isFalse,
        );
      });

      blocTest<OtpCubit, OtpState>(
        'keeps counting after a wrong code',
        setUp: () =>
            verifyReturns(const ApiSuccess(VerifyCodeResult.wrongCode)),
        build: build,
        seed: () => const OtpState(secondsSinceSent: 30),
        act: (cubit) => cubit.verify(phone: phone, code: code),
        skip: 1,
        expect: () => [
          _state(OtpStatus.wrongCode)
              .having((s) => s.secondsSinceSent, 'secondsSinceSent', 30),
        ],
      );

      blocTest<OtpCubit, OtpState>(
        'restarts after a resend',
        setUp: () => sendReturns(const ApiSuccess(SendCodeResult.sent)),
        build: build,
        seed: () => const OtpState(secondsSinceSent: 70),
        act: (cubit) => cubit.resend(phone),
        skip: 1,
        expect: () => [
          _state(
            OtpStatus.codeResent,
            resendsLeft: 2,
          ).having((s) => s.secondsSinceSent, 'secondsSinceSent', 0),
        ],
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
