import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';

part 'transaction.freezed.dart';

@freezed
abstract class Transaction with _$Transaction {
  const factory Transaction({
    required String id,
    required TransactionType type,
    required Money amount,
    required String counterparty,
    required DateTime createdAt,
  }) = _Transaction;
}
