import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/l10n/gen/app_localizations.dart';

export 'package:pocket_wallet/l10n/gen/app_localizations.dart';

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

const appLocalizationsDelegates = <LocalizationsDelegate<dynamic>>[
  AppLocalizations.delegate,
  ...GlobalMaterialLocalizations.delegates,
];
