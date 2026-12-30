import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/repos/home_repository.dart';

class GetTransactionsUseCase {
  const GetTransactionsUseCase(this._repository);

  static const pageSize = 20;

  final HomeRepository _repository;

  Future<ApiResult<List<Transaction>>> call({required int offset}) =>
      _repository.getTransactions(offset: offset, limit: pageSize);
}
