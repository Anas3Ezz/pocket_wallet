import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_amount.dart';

void main() {
  group('TransactionAmount', () {
    test('keeps a valid value', () {
      expect(TransactionAmount(Money.parse('10')).value, Money.parse('10'));
    });

    test('accepts exactly 1', () {
      expect(TransactionAmount(Money.parse('1')).value, Money.parse('1'));
    });

    test('throws for a value below 1', () {
      expect(() => TransactionAmount(Money.parse('0.99')), throwsArgumentError);
    });

    test('throws for zero', () {
      expect(() => TransactionAmount(Money.parse('0')), throwsArgumentError);
    });

    test('throws for a negative value', () {
      expect(() => TransactionAmount(Money.parse('-10')), throwsArgumentError);
    });

    test('tryCreate returns an amount for a valid value', () {
      expect(
        TransactionAmount.tryCreate(Money.parse('1')),
        TransactionAmount(Money.parse('1')),
      );
    });

    test('tryCreate returns null for a value below 1', () {
      expect(TransactionAmount.tryCreate(Money.parse('0.99')), isNull);
    });

    test('tryCreate returns null for zero', () {
      expect(TransactionAmount.tryCreate(Money.parse('0')), isNull);
    });

    test('tryCreate returns null for a negative value', () {
      expect(TransactionAmount.tryCreate(Money.parse('-10')), isNull);
    });

    test('is equal to an amount with the same value', () {
      expect(
        TransactionAmount(Money.parse('5')),
        TransactionAmount(Money.parse('5.00')),
      );
    });

    test('is not equal to an amount with a different value', () {
      expect(
        TransactionAmount(Money.parse('5')),
        isNot(TransactionAmount(Money.parse('6'))),
      );
    });

    test('equal amounts have the same hashCode', () {
      expect(
        TransactionAmount(Money.parse('5')).hashCode,
        TransactionAmount(Money.parse('5.00')).hashCode,
      );
    });
  });
}
