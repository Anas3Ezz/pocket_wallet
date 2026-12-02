import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/entities/account.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/repos/home_repository.dart';

typedef HomeData = ({Account account, List<Transaction> recentTransactions});

class GetHomeDataUseCase {
  const GetHomeDataUseCase(this._repository);

  static const recentLimit = 5;

  final HomeRepository _repository;

  Future<ApiResult<HomeData>> call() async {
    final accountResult = await _repository.getAccount();
    final transactionsResult = await _repository.getTransactions();

    return switch ((accountResult, transactionsResult)) {
      (ApiFailure(:final failure), _) => ApiFailure(failure),
      (_, ApiFailure(:final failure)) => ApiFailure(failure),
      (ApiSuccess(data: final account), ApiSuccess(data: final transactions)) =>
        ApiSuccess((
          account: account,
          recentTransactions: _newestFirst(transactions),
        )),
    };
  }

  List<Transaction> _newestFirst(List<Transaction> transactions) {
    final sorted = [...transactions]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted.take(recentLimit).toList();
  }
}
