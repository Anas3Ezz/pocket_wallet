import 'package:meta/meta.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';

@immutable
class Transaction {
  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.counterparty,
    required this.createdAt,
  }) {
    if (amount.isNegative) {
      throw ArgumentError.value(amount, 'amount', 'must not be negative');
    }
  }

  final String id;
  final TransactionType type;
  final Money amount;
  final String counterparty;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) =>
      other is Transaction &&
      other.id == id &&
      other.type == type &&
      other.amount == amount &&
      other.counterparty == counterparty &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, type, amount, counterparty, createdAt);
}
