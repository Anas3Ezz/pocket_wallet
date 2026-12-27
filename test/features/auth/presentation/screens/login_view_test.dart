import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/login_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/screens/login_view.dart';

import '../../../../helpers/helpers.dart';

class _MockLoginCubit extends MockCubit<LoginState> implements LoginCubit;

void main() {
  late _MockLoginCubit cubit;

  setUp(() {
    cubit = _MockLoginCubit();
  });

  Future<void> pumpLoginView(WidgetTester tester, LoginState state) {
    when(() => cubit.state).thenReturn(state);
    tester.useSmallPhoneScreen();
    return tester.pumpApp(
      BlocProvider<LoginCubit>.value(value: cubit, child: const LoginView()),
    );
  }

  group('LoginView', () {
    testWidgets('sends the typed number when send code is tapped', (
      tester,
    ) async {
      when(() => cubit.sendCode(any())).thenAnswer((_) async {});
      await pumpLoginView(tester, const LoginIdle());

      await tester.enterText(find.byType(TextField), '01012345678');
      await tester.tap(find.text('Send code'));

      verify(() => cubit.sendCode('01012345678')).called(1);
    });

    testWidgets('ignores letters in the phone field', (tester) async {
      await pumpLoginView(tester, const LoginIdle());

      await tester.enterText(find.byType(TextField), '010abc');

      expect(find.text('010'), findsOneWidget);
    });

    testWidgets('disables send code while sending', (tester) async {
      await pumpLoginView(tester, const LoginSending());

      final button = tester.widget<FilledButton>(find.byType(FilledButton));

      expect(button.onPressed, isNull);
    });

    testWidgets('shows the invalid number message', (tester) async {
      await pumpLoginView(tester, const LoginInvalidPhone());

      expect(find.text('Enter a valid Egyptian mobile number'), findsOneWidget);
    });

    testWidgets('shows the lockout message', (tester) async {
      await pumpLoginView(tester, const LoginLockedOut());

      expect(find.text('Too many tries. Try again in 2 hours'), findsOneWidget);
    });

    testWidgets('shows the network error message', (tester) async {
      await pumpLoginView(tester, const LoginError(NetworkFailure()));

      expect(
        find.text('Check your internet connection and try again'),
        findsOneWidget,
      );
    });

    testWidgets('keeps the phone field left to right in RTL', (tester) async {
      when(() => cubit.state).thenReturn(const LoginIdle());
      tester.useSmallPhoneScreen();
      await tester.pumpApp(
        BlocProvider<LoginCubit>.value(value: cubit, child: const LoginView()),
        textDirection: TextDirection.rtl,
      );

      expect(
        Directionality.of(tester.element(find.byType(TextField))),
        TextDirection.ltr,
      );
    });
  });
}
