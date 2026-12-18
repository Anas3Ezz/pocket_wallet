import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/logout_usecase.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository repository;
  late LogoutUseCase useCase;

  setUp(() {
    repository = _MockAuthRepository();
    useCase = LogoutUseCase(repository);
  });

  group('LogoutUseCase', () {
    test('returns the result from the repository', () async {
      when(() => repository.logout())
          .thenAnswer((_) async => const ApiSuccess<void>(null));

      final result = await useCase();

      expect(result, isA<ApiSuccess<void>>());
      verify(() => repository.logout()).called(1);
    });

    test('returns the failure from the repository', () async {
      when(() => repository.logout())
          .thenAnswer((_) async => const ApiFailure(UnknownFailure()));

      final result = await useCase();

      expect((result as ApiFailure<void>).failure, isA<UnknownFailure>());
    });
  });
}
