import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/presentation/bloc/locale_cubit.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const LanguageButton({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return BlocListener<LocaleCubit, LocaleState>(
      listener: (context, state) {
        if (state.failure == null) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.languageSaveError)));
      },
      child: TextButton(
        onPressed: () => unawaited(
          context.read<LocaleCubit>().changeLanguage(
            isArabic ? AppLanguage.en : AppLanguage.ar,
          ),
        ),
        child: Text(context.l10n.languageSwitchButton),
      ),
    );
  }
}
