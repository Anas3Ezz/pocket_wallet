import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

extension FailureMessage on Failure {
  String message(AppLocalizations l10n) => switch (this) {
    NetworkFailure() => l10n.errorNetwork,
    ServerFailure() => l10n.errorServer,
    UnknownFailure() => l10n.errorUnknown,
  };
}
