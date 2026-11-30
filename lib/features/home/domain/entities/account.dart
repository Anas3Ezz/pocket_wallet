import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:pocket_wallet/core/money/money.dart';

part 'account.freezed.dart';

/// The signed-in user's wallet account.
@freezed
abstract class Account with _$Account {
  // Freezed 4.0 does not parse the new `factory new(` syntax yet.
  // ignore: unnecessary_type_name_in_constructor
  const factory Account({
    required String id,
    required String holderName,
    required String phone,

    /// Owned by the server. Never computed from transactions in the app.
    required Money balance,
  }) = _Account;
}
