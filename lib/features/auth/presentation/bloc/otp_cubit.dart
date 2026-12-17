import 'package:bloc/bloc.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/send_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/verify_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/send_code_usecase.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/verify_code_usecase.dart';

part 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  OtpCubit(this._verifyCode, this._sendCode) : super(const OtpState());

  static const maxResends = 3;
  static const codeLifetimeSeconds = 120;
  static const resendAfterSeconds = 60;

  final VerifyCodeUseCase _verifyCode;
  final SendCodeUseCase _sendCode;

  Future<void> verify({required String phone, required String code}) async {
    _emitStatus(OtpStatus.loading);
    final result = await _verifyCode(phone: phone, code: code);
    if (isClosed) return;

    switch (result) {
      case ApiSuccess(:final data):
        _emitStatus(_statusFor(data));
      case ApiFailure(:final failure):
        _emitError(failure);
    }
  }

  Future<void> resend(String phone) async {
    _emitStatus(OtpStatus.loading);
    final result = await _sendCode(phone);
    if (isClosed) return;

    switch (result) {
      case ApiSuccess(data: SendCodeResult.sent):
        emit(
          OtpState(
            status: OtpStatus.codeResent,
            resendsLeft: state.resendsLeft - 1,
          ),
        );
      case ApiSuccess(data: SendCodeResult.lockedOut):
        _emitStatus(OtpStatus.lockedOut);
      case ApiFailure(:final failure):
        _emitError(failure);
    }
  }

  void tick() {
    final seconds = state.secondsSinceSent + 1;
    emit(
      OtpState(
        status: state.status,
        resendsLeft: state.resendsLeft,
        failure: state.failure,
        secondsSinceSent: seconds,
      ),
    );
    if (seconds == codeLifetimeSeconds) _codeExpired();
  }

  void _codeExpired() => _emitStatus(
    state.resendsLeft == 0 ? OtpStatus.lockedOut : OtpStatus.expired,
  );

  OtpStatus _statusFor(VerifyCodeResult result) {
    final noResendsLeft = state.resendsLeft == 0;
    return switch (result) {
      VerifyCodeResult.authenticated => OtpStatus.authenticated,
      VerifyCodeResult.pinRequired => OtpStatus.pinRequired,
      VerifyCodeResult.wrongCode => OtpStatus.wrongCode,
      VerifyCodeResult.expired =>
        noResendsLeft ? OtpStatus.lockedOut : OtpStatus.expired,
      VerifyCodeResult.tooManyTries =>
        noResendsLeft ? OtpStatus.lockedOut : OtpStatus.tooManyTries,
    };
  }

  void _emitStatus(OtpStatus status) => emit(
    OtpState(
      status: status,
      resendsLeft: state.resendsLeft,
      secondsSinceSent: state.secondsSinceSent,
    ),
  );

  void _emitError(Failure failure) => emit(
    OtpState(
      status: OtpStatus.error,
      resendsLeft: state.resendsLeft,
      failure: failure,
      secondsSinceSent: state.secondsSinceSent,
    ),
  );
}
