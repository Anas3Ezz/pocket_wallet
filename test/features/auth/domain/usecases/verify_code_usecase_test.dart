import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/verify_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/verify_code_usecase.dart';

class _MockAuthRepository extends Mock implements AuthRepository;

void main() {
  late _MockAuthRepository repository;
  late VerifyCodeUseCase useCase;

  const phone = '+201012345678';
  const code = '123456';

  setUp(() {
    repository = _MockAuthRepository();
    useCase = VerifyCodeUseCase(repository);
  });

  group('VerifyCodeUseCase', () {
    test('returns the result from the repository', () async {
      when(
        () => repository.verifyCode(phone: phone, code: code),
      ).thenAnswer((_) async => const ApiSuccess(VerifyCodeResult.wrongCode));

      final result = await useCase(phone: phone, code: code);

      expect(
        (result as ApiSuccess<VerifyCodeResult>).data,
        VerifyCodeResult.wrongCode,
      );
    });

    test('returns the failure from the repository', () async {
      when(() => repository.verifyCode(phone: phone, code: code))
          .thenAnswer((_) async => const ApiFailure(ServerFailure()));

      final result = await useCase(phone: phone, code: code);

      expect(
        (result as ApiFailure<VerifyCodeResult>).failure,
        isA<ServerFailure>(),
      );
    });
  });
}
