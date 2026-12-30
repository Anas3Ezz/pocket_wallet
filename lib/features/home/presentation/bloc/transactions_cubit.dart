import 'package:bloc/bloc.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/usecases/get_transactions_usecase.dart';

part 'transactions_state.dart';

class TransactionsCubit extends Cubit<TransactionsState> {
  TransactionsCubit(this._getTransactions) : super(const TransactionsLoading());

  final GetTransactionsUseCase _getTransactions;
  bool _loadingMore = false;

  Future<void> load() async {
    emit(const TransactionsLoading());
    final result = await _fetch(offset: 0);
    if (isClosed) return;
    emit(switch (result) {
      ApiSuccess(:final data) => TransactionsLoaded(
        data,
        hasMore: _isFullPage(data),
      ),
      ApiFailure(:final failure) => TransactionsError(failure),
    });
  }

  Future<void> loadMore() async {
    final current = state;
    if (_loadingMore || current is! TransactionsLoaded) return;
    if (!current.hasMore || current.loadMoreFailed) return;

    _loadingMore = true;
    final loaded = current.transactions;
    final result = await _fetch(offset: loaded.length);
    _loadingMore = false;
    if (isClosed) return;
    emit(switch (result) {
      ApiSuccess(:final data) => TransactionsLoaded([
        ...loaded,
        ...data,
      ], hasMore: _isFullPage(data)),
      ApiFailure() => TransactionsLoaded(
        loaded,
        hasMore: true,
        loadMoreFailed: true,
      ),
    });
  }

  Future<void> retryLoadMore() async {
    if (state case TransactionsLoaded(
      :final transactions,
      loadMoreFailed: true,
    )) {
      emit(TransactionsLoaded(transactions, hasMore: true));
      await loadMore();
    }
  }

  Future<ApiResult<List<Transaction>>> _fetch({required int offset}) async {
    try {
      return await _getTransactions(offset: offset);
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      return const ApiFailure(UnknownFailure());
    }
  }

  bool _isFullPage(List<Transaction> page) =>
      page.length == GetTransactionsUseCase.pageSize;
}
