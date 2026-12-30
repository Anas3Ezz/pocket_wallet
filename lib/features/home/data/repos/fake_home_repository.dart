import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/entities/account.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_amount.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';
import 'package:pocket_wallet/features/home/domain/repos/home_repository.dart';

class FakeHomeRepository implements HomeRepository {
  @override
  Future<ApiResult<Account>> getAccount() async {
    return ApiSuccess(
      Account(
        id: 'acc-1',
        holderName: 'Anas',
        phone: '01000000000',
        balance: Money.parse('1250.50'),
      ),
    );
  }

  @override
  Future<ApiResult<List<Transaction>>> getTransactions({
    required int offset,
    required int limit,
  }) async {
    final transactions = [
      _transaction(
        '6',
        TransactionType.moneyIn,
        '50.00',
        'Client C',
        DateTime(2026, 11, 15, 10),
      ),
      _transaction(
        '1',
        TransactionType.moneyOut,
        '200.00',
        'Ahmed',
        DateTime(2026, 11, 22, 14, 5),
      ),
      _transaction(
        '3',
        TransactionType.moneyOut,
        '75.50',
        'Mona',
        DateTime(2026, 11, 20, 18, 12),
      ),
      _transaction(
        '2',
        TransactionType.moneyIn,
        '1500.00',
        'Client A',
        DateTime(2026, 11, 21, 9, 30),
      ),
      _transaction(
        '5',
        TransactionType.moneyOut,
        '300.00',
        'Mom',
        DateTime(2026, 11, 17, 20, 45),
      ),
      _transaction(
        '4',
        TransactionType.moneyIn,
        '800.00',
        'Client B',
        DateTime(2026, 11, 18, 11),
      ),
      for (var i = 0; i < 44; i++)
        _transaction(
          '${i + 7}',
          i.isEven ? TransactionType.moneyOut : TransactionType.moneyIn,
          '${25 + i * 10}.00',
          i.isEven ? 'Electricity' : 'Client A',
          DateTime(2026, 11, 14 - i, 8 + i % 12, i),
        ),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return ApiSuccess(transactions.skip(offset).take(limit).toList());
  }

  Transaction _transaction(
    String id,
    TransactionType type,
    String amount,
    String counterparty,
    DateTime createdAt,
  ) {
    return Transaction(
      id: id,
      type: type,
      amount: TransactionAmount(Money.parse(amount)),
      counterparty: counterparty,
      createdAt: createdAt,
    );
  }
}
