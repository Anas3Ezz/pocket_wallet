import 'package:bloc/bloc.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/save_pin_usecase.dart';
import 'package:pocket_wallet/features/auth/domain/validators/pin_validator.dart';

part 'create_pin_state.dart';

class CreatePinCubit extends Cubit<CreatePinState> {
  CreatePinCubit(this._savePin) : super(const CreatePinState());

  final SavePinUseCase _savePin;

  Future<void> pinCompleted(String pin) async {
    switch (state.step) {
      case CreatePinStep.enter:
        _enterPin(pin);
      case CreatePinStep.confirm:
        await _confirmPin(pin);
    }
  }

  void _enterPin(String pin) {
    if (!isStrongPin(pin)) {
      emit(const CreatePinState(status: CreatePinStatus.weakPin));
      return;
    }
    emit(CreatePinState(step: CreatePinStep.confirm, firstPin: pin));
  }

  Future<void> _confirmPin(String pin) async {
    if (pin != state.firstPin) {
      emit(_confirm(CreatePinStatus.mismatch));
      return;
    }

    emit(_confirm(CreatePinStatus.saving));
    final result = await _savePin(pin);
    if (isClosed) return;

    emit(switch (result) {
      ApiSuccess() => _confirm(CreatePinStatus.saved),
      ApiFailure(:final failure) => _confirm(CreatePinStatus.error, failure),
    });
  }

  CreatePinState _confirm(CreatePinStatus status, [Failure? failure]) =>
      CreatePinState(
        step: CreatePinStep.confirm,
        status: status,
        firstPin: state.firstPin,
        failure: failure,
      );
}
