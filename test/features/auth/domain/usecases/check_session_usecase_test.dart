import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/check_session_usecase.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository repository;
  late CheckSessionUseCase useCase;

  setUp(() {
    repository = _MockAuthRepository();
    useCase = CheckSessionUseCase(repository);
  });

  group('CheckSessionUseCase', () {
    test('returns the result from the repository', () async {
      when(() => repository.hasSession())
          .thenAnswer((_) async => const ApiSuccess<bool>(true));

      final result = await useCase();

      expect(result, isA<ApiSuccess<bool>>());
      verify(() => repository.hasSession()).called(1);
    });

    test('returns the failure from the repository', () async {
      when(() => repository.hasSession())
          .thenAnswer((_) async => const ApiFailure(UnknownFailure()));

      final result = await useCase();

      expect((result as ApiFailure<bool>).failure, isA<UnknownFailure>());
    });
  });
}
