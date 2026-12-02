import 'package:decimal/decimal.dart';
import 'package:pocket_wallet/core/money/money.dart';

extension MoneyFormatter on Money {
  String format({String currency = 'EGP'}) {
    final rounded = amount.round(scale: 2);
    final [whole, fraction] = rounded.abs().toStringAsFixed(2).split('.');
    final grouped = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final sign = rounded < Decimal.zero ? '-' : '';
    return '$sign$grouped.$fraction $currency';
  }
}
