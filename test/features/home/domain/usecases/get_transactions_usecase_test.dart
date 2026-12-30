import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/repos/home_repository.dart';
import 'package:pocket_wallet/features/home/domain/usecases/get_transactions_usecase.dart';

class _MockHomeRepository extends Mock implements HomeRepository;

void main() {
  late _MockHomeRepository repository;

  setUp(() => repository = _MockHomeRepository());

  group('GetTransactionsUseCase', () {
    test('asks for a page of 20 from the offset', () async {
      const page = ApiSuccess(<Transaction>[]);
      when(() => repository.getTransactions(offset: 40, limit: 20))
          .thenAnswer((_) async => page);

      final result = await GetTransactionsUseCase(repository)(offset: 40);

      expect(result, same(page));
    });

    test('returns the failure from the repository', () async {
      const failure = ApiFailure<List<Transaction>>(NetworkFailure());
      when(() => repository.getTransactions(offset: 0, limit: 20))
          .thenAnswer((_) async => failure);

      final result = await GetTransactionsUseCase(repository)(offset: 0);

      expect(result, same(failure));
    });
  });
}
