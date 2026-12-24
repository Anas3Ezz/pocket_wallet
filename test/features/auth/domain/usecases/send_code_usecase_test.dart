import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/send_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/send_code_usecase.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository repository;
  late SendCodeUseCase useCase;

  const phone = '+201012345678';

  setUp(() {
    repository = _MockAuthRepository();
    useCase = SendCodeUseCase(repository);
  });

  group('SendCodeUseCase', () {
    test('returns the result from the repository', () async {
      when(() => repository.sendCode(phone))
          .thenAnswer((_) async => const ApiSuccess(SendCodeResult.lockedOut));

      final result = await useCase(phone);

      expect(result, isA<ApiSuccess<SendCodeResult>>());
      expect(
        (result as ApiSuccess<SendCodeResult>).data,
        SendCodeResult.lockedOut,
      );
    });

    test('returns the failure from the repository', () async {
      when(() => repository.sendCode(phone))
          .thenAnswer((_) async => const ApiFailure(NetworkFailure()));

      final result = await useCase(phone);

      expect(
        (result as ApiFailure<SendCodeResult>).failure,
        isA<NetworkFailure>(),
      );
    });
  });
}
