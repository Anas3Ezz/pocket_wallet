part of 'transactions_cubit.dart';

sealed class TransactionsState {
  const TransactionsState();
}

final class TransactionsLoading extends TransactionsState {
  const TransactionsLoading();
}

final class TransactionsLoaded extends TransactionsState {
  const TransactionsLoaded(
    this.transactions, {
    required this.hasMore,
    this.loadMoreFailed = false,
  });

  final List<Transaction> transactions;
  final bool hasMore;
  final bool loadMoreFailed;
}

final class TransactionsError extends TransactionsState {
  const TransactionsError(this.failure);

  final Failure failure;
}
