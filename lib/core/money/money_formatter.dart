import 'package:pocket_wallet/core/money/money.dart';

const _arabicDigits = '٠١٢٣٤٥٦٧٨٩';

extension MoneyFormatter on Money {
  String format({required String languageCode, String currency = 'EGP'}) {
    final rounded = amount.round(scale: 2);
    final [whole, fraction] = rounded.abs().toStringAsFixed(2).split('.');
    final grouped = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final sign = Money(rounded).isNegative ? '-' : '';
    final number = '$sign$grouped.$fraction';
    final digits = languageCode == 'ar' ? _toArabicDigits(number) : number;
    return '$digits $currency';
  }
}

String _toArabicDigits(String number) => number.replaceAllMapped(
  RegExp('[0-9.,]'),
  (match) => switch (match[0]!) {
    ',' => '٬',
    '.' => '٫',
    final digit => _arabicDigits[int.parse(digit)],
  },
);
