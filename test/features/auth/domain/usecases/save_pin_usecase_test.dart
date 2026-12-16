import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/save_pin_usecase.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository repository;
  late SavePinUseCase useCase;

  const pin = '482915';

  setUp(() {
    repository = _MockAuthRepository();
    useCase = SavePinUseCase(repository);
  });

  group('SavePinUseCase', () {
    test('saves the PIN through the repository', () async {
      when(() => repository.savePin(pin))
          .thenAnswer((_) async => const ApiSuccess(null));

      final result = await useCase(pin);

      expect(result, isA<ApiSuccess<void>>());
      verify(() => repository.savePin(pin)).called(1);
    });

    test('returns the failure from the repository', () async {
      when(() => repository.savePin(pin))
          .thenAnswer((_) async => const ApiFailure(NetworkFailure()));

      final result = await useCase(pin);

      expect((result as ApiFailure<void>).failure, isA<NetworkFailure>());
    });
  });
}
