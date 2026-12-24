import 'package:bloc/bloc.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/send_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/send_code_usecase.dart';
import 'package:pocket_wallet/features/auth/domain/validators/phone_validator.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  LoginCubit(this._sendCode) : super(const LoginIdle());

  final SendCodeUseCase _sendCode;

  Future<void> sendCode(String input) async {
    final phone = normalizePhone(input);
    if (phone == null) {
      emit(const LoginInvalidPhone());
      return;
    }

    emit(const LoginSending());
    final result = await _sendCode(phone);
    if (isClosed) return;

    emit(switch (result) {
      ApiSuccess(data: SendCodeResult.sent) => LoginCodeSent(phone),
      ApiSuccess(data: SendCodeResult.lockedOut) => const LoginLockedOut(),
      ApiFailure(:final failure) => LoginError(failure),
    });
  }
}
