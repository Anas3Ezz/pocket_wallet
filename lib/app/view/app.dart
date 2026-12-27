import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/core/theme/app_theme.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/presentation/bloc/locale_cubit.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const App({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocProvider<LocaleCubit>.value(
      value: getIt<LocaleCubit>(),
      child: BlocSelector<LocaleCubit, LocaleState, AppLanguage?>(
        selector: (state) => state.language,
        builder: (context, language) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          locale: language == null ? null : Locale(language.name),
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: getIt<GoRouter>(),
        ),
      ),
    );
  }
}
