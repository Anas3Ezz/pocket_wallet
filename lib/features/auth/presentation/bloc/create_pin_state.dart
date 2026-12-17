part of 'create_pin_cubit.dart';

enum CreatePinStep { enter, confirm }

enum CreatePinStatus { idle, weakPin, mismatch, saving, saved, error }

final class CreatePinState {
  const CreatePinState({
    this.step = CreatePinStep.enter,
    this.status = CreatePinStatus.idle,
    this.firstPin = '',
    this.failure,
  });

  final CreatePinStep step;
  final CreatePinStatus status;
  final String firstPin;
  final Failure? failure;
}
