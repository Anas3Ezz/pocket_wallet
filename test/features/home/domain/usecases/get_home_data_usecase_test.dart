import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/entities/account.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_amount.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';
import 'package:pocket_wallet/features/home/domain/repos/home_repository.dart';
import 'package:pocket_wallet/features/home/domain/usecases/get_home_data_usecase.dart';

class _MockHomeRepository extends Mock implements HomeRepository;

void main() {
  late _MockHomeRepository repository;
  late GetHomeDataUseCase useCase;

  final account = Account(
    id: 'acc-1',
    holderName: 'Anas',
    phone: '01000000000',
    balance: Money.parse('1250.50'),
  );

  Transaction transactionOnDay(int day) => Transaction(
    id: '$day',
    type: TransactionType.moneyOut,
    amount: TransactionAmount(Money.parse('10')),
    counterparty: 'Ahmed',
    createdAt: DateTime(2026, 11, day),
  );

  setUp(() {
    repository = _MockHomeRepository();
    useCase = GetHomeDataUseCase(repository);
    when(() => repository.getAccount())
        .thenAnswer((_) async => ApiSuccess(account));
  });

  group('GetHomeDataUseCase', () {
    test('returns the account', () async {
      when(() => repository.getTransactions(offset: 0, limit: 5))
          .thenAnswer((_) async => const ApiSuccess([]));

      final result = await useCase();

      expect(result, isA<ApiSuccess<HomeData>>());
      expect((result as ApiSuccess<HomeData>).data.account, account);
    });

    test('returns the 5 most recent transactions', () async {
      final recent = [for (var day = 5; day >= 1; day--) transactionOnDay(day)];
      when(() => repository.getTransactions(offset: 0, limit: 5))
          .thenAnswer((_) async => ApiSuccess(recent));

      final result = await useCase() as ApiSuccess<HomeData>;

      expect(result.data.recentTransactions, recent);
    });

    test('returns the failure when the account fails', () async {
      const failure = NetworkFailure();
      when(() => repository.getAccount())
          .thenAnswer((_) async => const ApiFailure(failure));
      when(() => repository.getTransactions(offset: 0, limit: 5))
          .thenAnswer((_) async => const ApiSuccess([]));

      final result = await useCase();

      expect((result as ApiFailure<HomeData>).failure, failure);
    });

    test('returns the failure when the transactions fail', () async {
      const failure = ServerFailure();
      when(() => repository.getTransactions(offset: 0, limit: 5))
          .thenAnswer((_) async => const ApiFailure(failure));

      final result = await useCase();

      expect((result as ApiFailure<HomeData>).failure, failure);
    });

    test('returns the account failure when both calls fail', () async {
      when(() => repository.getAccount())
          .thenAnswer((_) async => const ApiFailure(NetworkFailure()));
      when(() => repository.getTransactions(offset: 0, limit: 5))
          .thenAnswer((_) async => const ApiFailure(ServerFailure()));

      final result = await useCase();

      expect((result as ApiFailure<HomeData>).failure, isA<NetworkFailure>());
    });
  });
}
