import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/entities/account.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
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
    amount: Money.parse('10'),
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
      when(() => repository.getTransactions())
          .thenAnswer((_) async => const ApiSuccess([]));

      final result = await useCase();

      expect(result, isA<ApiSuccess<HomeData>>());
      expect((result as ApiSuccess<HomeData>).data.account, account);
    });

    test('returns transactions newest first', () async {
      when(() => repository.getTransactions()).thenAnswer(
        (_) async => ApiSuccess([
          transactionOnDay(1),
          transactionOnDay(3),
          transactionOnDay(2),
        ]),
      );

      final result = await useCase() as ApiSuccess<HomeData>;

      expect(result.data.recentTransactions, [
        transactionOnDay(3),
        transactionOnDay(2),
        transactionOnDay(1),
      ]);
    });

    test('returns only the 5 most recent transactions', () async {
      when(() => repository.getTransactions()).thenAnswer(
        (_) async => ApiSuccess([
          for (var day = 1; day <= 7; day++) transactionOnDay(day),
        ]),
      );

      final result = await useCase() as ApiSuccess<HomeData>;

      expect(result.data.recentTransactions, [
        for (var day = 7; day >= 3; day--) transactionOnDay(day),
      ]);
    });

    test('returns the failure when the account fails', () async {
      const failure = NetworkFailure();
      when(() => repository.getAccount())
          .thenAnswer((_) async => const ApiFailure(failure));
      when(() => repository.getTransactions())
          .thenAnswer((_) async => const ApiSuccess([]));

      final result = await useCase();

      expect((result as ApiFailure<HomeData>).failure, failure);
    });

    test('returns the failure when the transactions fail', () async {
      const failure = ServerFailure();
      when(() => repository.getTransactions())
          .thenAnswer((_) async => const ApiFailure(failure));

      final result = await useCase();

      expect((result as ApiFailure<HomeData>).failure, failure);
    });

    test('returns the account failure when both calls fail', () async {
      when(() => repository.getAccount())
          .thenAnswer((_) async => const ApiFailure(NetworkFailure()));
      when(() => repository.getTransactions())
          .thenAnswer((_) async => const ApiFailure(ServerFailure()));

      final result = await useCase();

      expect((result as ApiFailure<HomeData>).failure, isA<NetworkFailure>());
    });

    test('returns an unknown failure when the repository throws', () async {
      when(() => repository.getTransactions()).thenThrow(Exception('boom'));

      final result = await useCase();

      expect((result as ApiFailure<HomeData>).failure, isA<UnknownFailure>());
    });

    test(
      'returns an unknown failure when a future completes with an error',
      () async {
        when(() => repository.getTransactions())
            .thenAnswer((_) async => throw Exception('boom'));

        final result = await useCase();

        expect((result as ApiFailure<HomeData>).failure, isA<UnknownFailure>());
      },
    );
  });
}
