import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/core/money/money_formatter.dart';

void main() {
  group('MoneyFormatter', () {
    test('formats zero as 0.00 EGP', () {
      expect(Money.parse('0').format(languageCode: 'en'), '0.00 EGP');
    });

    test('always shows 2 decimal places', () {
      expect(Money.parse('75.5').format(languageCode: 'en'), '75.50 EGP');
    });

    test('groups thousands with commas', () {
      expect(Money.parse('1250.5').format(languageCode: 'en'), '1,250.50 EGP');
    });

    test('groups millions with commas', () {
      expect(
        Money.parse('1234567.89').format(languageCode: 'en'),
        '1,234,567.89 EGP',
      );
    });

    test('keeps the minus sign before the number', () {
      expect(Money.parse('-1500').format(languageCode: 'en'), '-1,500.00 EGP');
    });

    test('does not show a minus sign when it rounds to zero', () {
      expect(Money.parse('-0.001').format(languageCode: 'en'), '0.00 EGP');
    });

    test('rounds to 2 decimal places', () {
      expect(Money.parse('10.005').format(languageCode: 'en'), '10.01 EGP');
    });

    test('uses Arabic digits and separators in Arabic', () {
      expect(Money.parse('1250.5').format(languageCode: 'ar'), '١٬٢٥٠٫٥٠ EGP');
    });

    test('rounds to 2 decimal places in Arabic', () {
      expect(Money.parse('10.005').format(languageCode: 'ar'), '١٠٫٠١ EGP');
    });

    test('keeps the minus sign in Arabic', () {
      expect(Money.parse('-1500').format(languageCode: 'ar'), '-١٬٥٠٠٫٠٠ EGP');
    });
  });
}
