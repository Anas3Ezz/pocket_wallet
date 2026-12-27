import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/presentation/bloc/locale_cubit.dart';
import 'package:pocket_wallet/features/settings/presentation/widgets/language_button.dart';

import '../../../../helpers/helpers.dart';

void main() {
  late MockLocaleCubit cubit;

  setUp(() => cubit = MockLocaleCubit());

  Future<void> pumpButton(WidgetTester tester, String languageCode) =>
      tester.pumpApp(
        const Scaffold(body: LanguageButton()),
        locale: Locale(languageCode),
        localeCubit: cubit,
      );

  group('LanguageButton', () {
    testWidgets('switches to Arabic from English', (tester) async {
      await pumpButton(tester, 'en');

      await tester.tap(find.text('العربية'));

      verify(() => cubit.changeLanguage(AppLanguage.ar)).called(1);
    });

    testWidgets('switches to English from Arabic', (tester) async {
      await pumpButton(tester, 'ar');

      await tester.tap(find.text('English'));

      verify(() => cubit.changeLanguage(AppLanguage.en)).called(1);
    });

    testWidgets('shows a message when saving fails', (tester) async {
      final states = StreamController<LocaleState>();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: const LocaleState());
      await pumpButton(tester, 'en');

      states.add(const LocaleState(failure: UnknownFailure()));
      await tester.pump();

      expect(
        find.text("Couldn't save your language. Try again"),
        findsOneWidget,
      );
    });
  });
}
