import 'package:decimal/decimal.dart';
import 'package:pocket_wallet/core/money/money.dart';

extension MoneyFormatter on Money {
  String format({String currency = 'EGP'}) {
    final [whole, fraction] = amount.abs().toStringAsFixed(2).split('.');
    final grouped = whole.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (_) => ',',
    );
    final sign = amount < Decimal.zero ? '-' : '';
    return '$sign$grouped.$fraction $currency';
  }
}
