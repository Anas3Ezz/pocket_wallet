import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';

void main() {
  Transaction transactionOf(String amount) => Transaction(
    id: '1',
    type: TransactionType.moneyOut,
    amount: Money.parse(amount),
    counterparty: 'Ahmed',
    createdAt: DateTime(2026, 11, 22),
  );

  group('Transaction', () {
    test('accepts a positive amount', () {
      expect(transactionOf('10').amount, Money.parse('10'));
    });

    test('accepts a zero amount', () {
      expect(transactionOf('0').amount, Money.parse('0'));
    });

    test('rejects a negative amount', () {
      expect(() => transactionOf('-10'), throwsArgumentError);
    });

    test('is equal to a transaction with the same values', () {
      expect(transactionOf('10'), transactionOf('10'));
    });

    test('has the same hashCode as an equal transaction', () {
      expect(transactionOf('10').hashCode, transactionOf('10').hashCode);
    });

    test('is not equal to a transaction with a different amount', () {
      expect(transactionOf('10'), isNot(transactionOf('11')));
    });
  });
}
