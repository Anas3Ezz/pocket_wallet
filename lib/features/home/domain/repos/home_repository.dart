import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/entities/account.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';

abstract interface class HomeRepository {
  Future<ApiResult<Account>> getAccount();

  Future<ApiResult<List<Transaction>>> getTransactions({
    required int offset,
    required int limit,
  });
}
