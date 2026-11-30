import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';

part 'transaction.freezed.dart';

/// A single movement of money in or out of the account.
@freezed
abstract class Transaction with _$Transaction {
  // Freezed 4.0 does not parse the new `factory new(` syntax yet.
  // ignore: unnecessary_type_name_in_constructor
  const factory Transaction({
    required String id,
    required TransactionType type,

    /// Always positive. [type] gives the direction.
    required Money amount,

    /// The person or business on the other side.
    required String counterparty,
    required DateTime createdAt,
  }) = _Transaction;
}
