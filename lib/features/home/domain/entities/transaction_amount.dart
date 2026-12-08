import 'package:meta/meta.dart';
import 'package:pocket_wallet/core/money/money.dart';

@immutable
class TransactionAmount {
  factory TransactionAmount(Money value) {
    if (value < minimum) {
      throw ArgumentError.value(value, 'value', 'must be at least 1');
    }
    return TransactionAmount._(value);
  }

  const TransactionAmount._(this.value);

  static final minimum = Money.parse('1');

  final Money value;

  static TransactionAmount? tryCreate(Money value) =>
      value < minimum ? null : TransactionAmount._(value);

  @override
  bool operator ==(Object other) =>
      other is TransactionAmount && other.value == value;

  @override
  int get hashCode => value.hashCode;
}
