part of 'otp_cubit.dart';

enum OtpStatus {
  idle,
  loading,
  wrongCode,
  expired,
  tooManyTries,
  codeResent,
  error,
  pinRequired,
  authenticated,
  lockedOut,
}

final class OtpState {
  const OtpState({
    this.status = OtpStatus.idle,
    this.resendsLeft = OtpCubit.maxResends,
    this.failure,
  });

  final OtpStatus status;
  final int resendsLeft;
  final Failure? failure;
}
