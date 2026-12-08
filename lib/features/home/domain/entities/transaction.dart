import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_amount.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';

part 'transaction.freezed.dart';

@freezed
abstract class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required TransactionType type,
    required TransactionAmount amount,
    required String counterparty,
    required DateTime createdAt,
  }) = _Transaction;
}
