import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/features/settings/presentation/bloc/locale_cubit.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

import 'mock_locale_cubit.dart';

extension PumpApp on WidgetTester {
  Future<void> pumpApp(
    Widget widget, {
    Locale? locale,
    TextDirection? textDirection,
    LocaleCubit? localeCubit,
  }) {
    return pumpWidget(
      BlocProvider<LocaleCubit>.value(
        value: localeCubit ?? MockLocaleCubit(),
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: textDirection == null
              ? widget
              : Directionality(textDirection: textDirection, child: widget),
        ),
      ),
    );
  }
}
