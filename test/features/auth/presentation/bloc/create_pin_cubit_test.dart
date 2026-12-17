import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/save_pin_usecase.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/create_pin_cubit.dart';

class _MockSavePinUseCase extends Mock implements SavePinUseCase;

TypeMatcher<CreatePinState> _state(
  CreatePinStep step,
  CreatePinStatus status,
) => isA<CreatePinState>()
    .having((s) => s.step, 'step', step)
    .having((s) => s.status, 'status', status);

void main() {
  late _MockSavePinUseCase savePin;

  const pin = '482915';
  const confirming = CreatePinState(step: CreatePinStep.confirm, firstPin: pin);

  setUp(() {
    savePin = _MockSavePinUseCase();
  });

  CreatePinCubit build() => CreatePinCubit(savePin);

  group('CreatePinCubit', () {
    test('starts on the enter step', () {
      expect(build().state, _state(CreatePinStep.enter, CreatePinStatus.idle));
    });

    blocTest<CreatePinCubit, CreatePinState>(
      'moves to confirm for a strong PIN',
      build: build,
      act: (cubit) => cubit.pinCompleted(pin),
      expect: () => [
        _state(
          CreatePinStep.confirm,
          CreatePinStatus.idle,
        ).having((s) => s.firstPin, 'firstPin', pin),
      ],
    );

    blocTest<CreatePinCubit, CreatePinState>(
      'stays on enter for a weak PIN',
      build: build,
      act: (cubit) => cubit.pinCompleted('123456'),
      expect: () => [_state(CreatePinStep.enter, CreatePinStatus.weakPin)],
    );

    blocTest<CreatePinCubit, CreatePinState>(
      'emits mismatch and saves nothing when the PINs differ',
      build: build,
      seed: () => confirming,
      act: (cubit) => cubit.pinCompleted('482916'),
      expect: () => [_state(CreatePinStep.confirm, CreatePinStatus.mismatch)],
      verify: (_) => verifyNever(() => savePin(any())),
    );

    blocTest<CreatePinCubit, CreatePinState>(
      'emits [saving, saved] when the PINs match',
      setUp: () =>
          when(() => savePin(pin))
              .thenAnswer((_) async => const ApiSuccess(null)),
      build: build,
      seed: () => confirming,
      act: (cubit) => cubit.pinCompleted(pin),
      expect: () => [
        _state(CreatePinStep.confirm, CreatePinStatus.saving),
        _state(CreatePinStep.confirm, CreatePinStatus.saved),
      ],
    );

    blocTest<CreatePinCubit, CreatePinState>(
      'emits [saving, error] when saving fails',
      setUp: () =>
          when(() => savePin(pin))
              .thenAnswer((_) async => const ApiFailure(NetworkFailure())),
      build: build,
      seed: () => confirming,
      act: (cubit) => cubit.pinCompleted(pin),
      expect: () => [
        _state(CreatePinStep.confirm, CreatePinStatus.saving),
        _state(
          CreatePinStep.confirm,
          CreatePinStatus.error,
        ).having((s) => s.failure, 'failure', isA<NetworkFailure>()),
      ],
    );
  });
}
