import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/otp_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/screens/otp_view.dart';

import '../../../../helpers/helpers.dart';

class _MockOtpCubit extends MockCubit<OtpState> implements OtpCubit;

void main() {
  late _MockOtpCubit cubit;

  const phone = '+201012345678';

  setUp(() {
    cubit = _MockOtpCubit();
    when(
      () => cubit.verify(
        phone: any(named: 'phone'),
        code: any(named: 'code'),
      ),
    ).thenAnswer((_) async {});
  });

  Future<void> pumpOtpView(
    WidgetTester tester, [
    OtpState state = const OtpState(),
  ]) {
    when(() => cubit.state).thenReturn(state);
    tester.useSmallPhoneScreen();
    return tester.pumpApp(
      BlocProvider<OtpCubit>.value(
        value: cubit,
        child: const OtpView(phone: phone),
      ),
    );
  }

  TextButton resendButton(WidgetTester tester) =>
      tester.widget<TextButton>(find.byType(TextButton));

  TextField codeField(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField));

  group('OtpView', () {
    testWidgets('verifies the code once 6 digits are typed', (tester) async {
      await pumpOtpView(tester);

      await tester.enterText(find.byType(TextField), '123456');

      verify(() => cubit.verify(phone: phone, code: '123456')).called(1);
    });

    testWidgets('does not verify fewer than 6 digits', (tester) async {
      await pumpOtpView(tester);

      await tester.enterText(find.byType(TextField), '12345');

      verifyNever(
        () => cubit.verify(
          phone: any(named: 'phone'),
          code: any(named: 'code'),
        ),
      );
    });

    testWidgets('ticks the cubit every second', (tester) async {
      await pumpOtpView(tester);

      await tester.pump(const Duration(seconds: 2));

      verify(() => cubit.tick()).called(2);
    });

    testWidgets('shows the time left', (tester) async {
      await pumpOtpView(tester, const OtpState(secondsSinceSent: 1));

      expect(find.text('Code expires in 1:59'), findsOneWidget);
    });

    testWidgets('disables the code field when the countdown ends', (
      tester,
    ) async {
      await pumpOtpView(tester, const OtpState(secondsSinceSent: 120));

      expect(find.text('Code expired'), findsOneWidget);
      expect(codeField(tester).enabled, isFalse);
    });

    testWidgets('clears the code after an error', (tester) async {
      final states = StreamController<OtpState>();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: const OtpState());
      await pumpOtpView(tester);
      await tester.enterText(find.byType(TextField), '12345');

      states.add(const OtpState(status: OtpStatus.error));
      await tester.pump();

      expect(find.text('12345'), findsNothing);
    });

    testWidgets('keeps the typed code when a second passes', (tester) async {
      final states = StreamController<OtpState>();
      addTearDown(states.close);
      whenListen(cubit, states.stream);
      await pumpOtpView(tester, const OtpState(status: OtpStatus.error));
      await tester.enterText(find.byType(TextField), '12345');

      states.add(const OtpState(status: OtpStatus.error, secondsSinceSent: 1));
      await tester.pump();

      expect(find.text('12345'), findsOneWidget);
    });

    testWidgets('disables resend for the first 60 seconds', (tester) async {
      await pumpOtpView(tester, const OtpState(secondsSinceSent: 59));

      expect(find.text('Resend code in 1s'), findsOneWidget);
      expect(resendButton(tester).onPressed, isNull);
    });

    testWidgets('enables resend after 60 seconds', (tester) async {
      await pumpOtpView(tester, const OtpState(secondsSinceSent: 60));

      expect(find.text('Resend code'), findsOneWidget);
      expect(resendButton(tester).onPressed, isNotNull);
    });

    testWidgets('keeps resend disabled when no resends are left', (
      tester,
    ) async {
      await pumpOtpView(
        tester,
        const OtpState(resendsLeft: 0, secondsSinceSent: 60),
      );

      expect(resendButton(tester).onPressed, isNull);
    });

    testWidgets('shows the wrong code message', (tester) async {
      await pumpOtpView(tester, const OtpState(status: OtpStatus.wrongCode));

      expect(find.text('Incorrect code. Try again'), findsOneWidget);
    });

    testWidgets('disables the code field after too many tries', (tester) async {
      await pumpOtpView(tester, const OtpState(status: OtpStatus.tooManyTries));

      expect(find.text('Too many tries. Request a new code'), findsOneWidget);
      expect(codeField(tester).enabled, isFalse);
    });
  });
}
