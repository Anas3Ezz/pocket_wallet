import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_amount.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';
import 'package:pocket_wallet/features/home/domain/usecases/get_transactions_usecase.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/transactions_cubit.dart';

class _MockGetTransactionsUseCase extends Mock
    implements GetTransactionsUseCase;

void main() {
  late _MockGetTransactionsUseCase getTransactions;

  List<Transaction> rows(int from, int count) => [
    for (var i = from; i < from + count; i++)
      Transaction(
        id: '$i',
        type: TransactionType.moneyOut,
        amount: TransactionAmount(Money.parse('10')),
        counterparty: 'Ahmed',
        createdAt: DateTime(2026, 11, 22),
      ),
  ];

  void stubPage(int offset, ApiResult<List<Transaction>> result) {
    when(() => getTransactions(offset: offset)).thenAnswer((_) async => result);
  }

  TypeMatcher<TransactionsLoaded> loaded(
    List<Transaction> transactions, {
    required bool hasMore,
    bool loadMoreFailed = false,
  }) => isA<TransactionsLoaded>()
      .having((s) => s.transactions, 'transactions', transactions)
      .having((s) => s.hasMore, 'hasMore', hasMore)
      .having((s) => s.loadMoreFailed, 'loadMoreFailed', loadMoreFailed);

  setUp(() => getTransactions = _MockGetTransactionsUseCase());

  TransactionsCubit build() => TransactionsCubit(getTransactions);

  group('TransactionsCubit load', () {
    test('initial state is loading', () {
      expect(build().state, isA<TransactionsLoading>());
    });

    blocTest<TransactionsCubit, TransactionsState>(
      'emits the first page and expects more when it is full',
      setUp: () => stubPage(0, ApiSuccess(rows(0, 20))),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<TransactionsLoading>(),
        loaded(rows(0, 20), hasMore: true),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'expects no more when the first page is short',
      setUp: () => stubPage(0, ApiSuccess(rows(0, 3))),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<TransactionsLoading>(),
        loaded(rows(0, 3), hasMore: false),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'emits the failure when the first page fails',
      setUp: () => stubPage(0, const ApiFailure(NetworkFailure())),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<TransactionsLoading>(),
        isA<TransactionsError>().having(
          (s) => s.failure,
          'failure',
          isA<NetworkFailure>(),
        ),
      ],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'emits an unknown failure and reports the error when it throws',
      setUp: () =>
          when(() => getTransactions(offset: 0)).thenThrow(Exception('boom')),
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<TransactionsLoading>(),
        isA<TransactionsError>().having(
          (s) => s.failure,
          'failure',
          isA<UnknownFailure>(),
        ),
      ],
      errors: () => [isA<Exception>()],
    );

    test('does not emit after it is closed while loading', () async {
      final page = Completer<ApiResult<List<Transaction>>>();
      when(() => getTransactions(offset: 0)).thenAnswer((_) => page.future);
      final cubit = build();

      final loading = cubit.load();
      await cubit.close();
      page.complete(ApiSuccess(rows(0, 20)));

      await expectLater(loading, completes);
      expect(cubit.state, isA<TransactionsLoading>());
    });
  });

  group('TransactionsCubit loadMore', () {
    blocTest<TransactionsCubit, TransactionsState>(
      'adds the next page after the loaded rows',
      setUp: () => stubPage(20, ApiSuccess(rows(20, 20))),
      build: build,
      seed: () => TransactionsLoaded(rows(0, 20), hasMore: true),
      act: (cubit) => cubit.loadMore(),
      expect: () => [loaded(rows(0, 40), hasMore: true)],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'expects no more after a short page',
      setUp: () => stubPage(20, ApiSuccess(rows(20, 4))),
      build: build,
      seed: () => TransactionsLoaded(rows(0, 20), hasMore: true),
      act: (cubit) => cubit.loadMore(),
      expect: () => [loaded(rows(0, 24), hasMore: false)],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'loads once when called twice quickly',
      setUp: () => stubPage(20, ApiSuccess(rows(20, 20))),
      build: build,
      seed: () => TransactionsLoaded(rows(0, 20), hasMore: true),
      act: (cubit) => Future.wait([cubit.loadMore(), cubit.loadMore()]),
      expect: () => [loaded(rows(0, 40), hasMore: true)],
      verify: (_) => verify(() => getTransactions(offset: 20)).called(1),
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'does nothing when there is no more',
      build: build,
      seed: () => TransactionsLoaded(rows(0, 3), hasMore: false),
      act: (cubit) => cubit.loadMore(),
      verify: (_) =>
          verifyNever(() => getTransactions(offset: any(named: 'offset'))),
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'does nothing before the first page is loaded',
      build: build,
      act: (cubit) => cubit.loadMore(),
      verify: (_) =>
          verifyNever(() => getTransactions(offset: any(named: 'offset'))),
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'keeps the rows when the next page fails',
      setUp: () => stubPage(20, const ApiFailure(NetworkFailure())),
      build: build,
      seed: () => TransactionsLoaded(rows(0, 20), hasMore: true),
      act: (cubit) => cubit.loadMore(),
      expect: () => [loaded(rows(0, 20), hasMore: true, loadMoreFailed: true)],
    );

    blocTest<TransactionsCubit, TransactionsState>(
      'does not load by itself after a failure',
      build: build,
      seed: () =>
          TransactionsLoaded(rows(0, 20), hasMore: true, loadMoreFailed: true),
      act: (cubit) => cubit.loadMore(),
      verify: (_) =>
          verifyNever(() => getTransactions(offset: any(named: 'offset'))),
    );

    test('does not emit after it is closed while loading more', () async {
      final page = Completer<ApiResult<List<Transaction>>>();
      stubPage(0, ApiSuccess(rows(0, 20)));
      when(() => getTransactions(offset: 20)).thenAnswer((_) => page.future);
      final cubit = build();
      await cubit.load();

      final loading = cubit.loadMore();
      await cubit.close();
      page.complete(ApiSuccess(rows(20, 20)));

      await expectLater(loading, completes);
      expect(cubit.state, loaded(rows(0, 20), hasMore: true));
    });
  });

  group('TransactionsCubit retryLoadMore', () {
    test('loads the next page after loading more threw', () async {
      stubPage(0, ApiSuccess(rows(0, 20)));
      when(() => getTransactions(offset: 20)).thenThrow(Exception('boom'));
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.load();
      await cubit.loadMore();
      expect(
        cubit.state,
        loaded(rows(0, 20), hasMore: true, loadMoreFailed: true),
      );

      stubPage(20, ApiSuccess(rows(20, 5)));
      await cubit.retryLoadMore();

      expect(cubit.state, loaded(rows(0, 25), hasMore: false));
    });

    blocTest<TransactionsCubit, TransactionsState>(
      'clears the error and adds the next page',
      setUp: () => stubPage(20, ApiSuccess(rows(20, 5))),
      build: build,
      seed: () =>
          TransactionsLoaded(rows(0, 20), hasMore: true, loadMoreFailed: true),
      act: (cubit) => cubit.retryLoadMore(),
      expect: () => [
        loaded(rows(0, 20), hasMore: true),
        loaded(rows(0, 25), hasMore: false),
      ],
    );
  });
}
