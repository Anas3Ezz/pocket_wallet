import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_wallet/core/money/money.dart';

part 'account.freezed.dart';

@freezed
abstract class Account with _$Account {
  const factory Account({
    required String id,
    required String holderName,
    required String phone,
    required Money balance,
  }) = _Account;
}
