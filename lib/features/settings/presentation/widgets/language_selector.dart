import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/presentation/bloc/locale_cubit.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

class const LanguageSelector({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    return BlocListener<LocaleCubit, LocaleState>(
      listener: (context, state) {
        if (state.failure == null) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(context.l10n.languageSaveError)));
      },
      child: SegmentedButton<AppLanguage>(
        expandedInsets: EdgeInsets.zero,
        showSelectedIcon: false,
        segments: [
          ButtonSegment(
            value: AppLanguage.en,
            label: Text(l10n.languageEnglish),
          ),
          ButtonSegment(
            value: AppLanguage.ar,
            label: Text(l10n.languageArabic),
          ),
        ],
        selected: {
          if (languageCode == 'ar') AppLanguage.ar else AppLanguage.en,
        },
        onSelectionChanged: (selection) => unawaited(
          context.read<LocaleCubit>().changeLanguage(selection.first),
        ),
      ),
    );
  }
}
