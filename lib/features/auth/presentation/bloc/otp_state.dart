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
    this.secondsSinceSent = 0,
  });

  final OtpStatus status;
  final int resendsLeft;
  final Failure? failure;
  final int secondsSinceSent;

  int get expiresIn => OtpCubit.codeLifetimeSeconds - secondsSinceSent;

  int get resendIn => OtpCubit.resendAfterSeconds - secondsSinceSent;

  bool get canResend =>
      status != OtpStatus.loading && resendIn <= 0 && resendsLeft > 0;
}
