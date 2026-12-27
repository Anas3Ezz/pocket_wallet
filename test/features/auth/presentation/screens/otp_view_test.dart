import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/otp_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/screens/otp_view.dart';
import 'package:pocket_wallet/l10n/l10n.dart';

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

    testWidgets('counts down to expiry', (tester) async {
      await pumpOtpView(tester);
      expect(find.text('Code expires in 2:00'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));

      expect(find.text('Code expires in 1:59'), findsOneWidget);
    });

    testWidgets('disables the code field when the countdown ends', (
      tester,
    ) async {
      await pumpOtpView(tester);

      await tester.pump(const Duration(seconds: 120));

      expect(find.text('Code expired'), findsOneWidget);
      expect(codeField(tester).enabled, isFalse);
    });

    testWidgets('tells the cubit when the code expires', (tester) async {
      await pumpOtpView(tester);

      await tester.pump(const Duration(seconds: 120));

      verify(() => cubit.codeExpired()).called(1);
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

    testWidgets('disables resend for the first 60 seconds', (tester) async {
      await pumpOtpView(tester);

      await tester.pump(const Duration(seconds: 59));

      expect(find.text('Resend code in 1s'), findsOneWidget);
      expect(resendButton(tester).onPressed, isNull);
    });

    testWidgets('enables resend after 60 seconds', (tester) async {
      await pumpOtpView(tester);

      await tester.pump(const Duration(seconds: 60));

      expect(find.text('Resend code'), findsOneWidget);
      expect(resendButton(tester).onPressed, isNotNull);
    });

    testWidgets('keeps resend disabled when no resends are left', (
      tester,
    ) async {
      await pumpOtpView(tester, const OtpState(resendsLeft: 0));

      await tester.pump(const Duration(seconds: 60));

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

    testWidgets('shows a progress indicator while loading', (tester) async {
      await pumpOtpView(tester, const OtpState(status: OtpStatus.loading));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('resends the code when resend is tapped', (tester) async {
      when(() => cubit.resend(any())).thenAnswer((_) async {});
      await pumpOtpView(tester);
      await tester.pump(const Duration(seconds: 60));

      await tester.tap(find.text('Resend code'));

      verify(() => cubit.resend(phone)).called(1);
    });

    testWidgets('clears the code and restarts the countdown on resend', (
      tester,
    ) async {
      final states = StreamController<OtpState>();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: const OtpState());
      await pumpOtpView(tester);
      await tester.enterText(find.byType(TextField), '12345');
      await tester.pump(const Duration(seconds: 30));

      states.add(const OtpState(status: OtpStatus.codeResent));
      await tester.pump();
      await tester.pump();

      expect(codeField(tester).controller?.text, isEmpty);
      expect(find.text('Code expires in 2:00'), findsOneWidget);
    });

    testWidgets('keeps the typed code when the code expires', (tester) async {
      final states = StreamController<OtpState>();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: const OtpState());
      await pumpOtpView(tester);
      await tester.enterText(find.byType(TextField), '12345');

      states.add(const OtpState(status: OtpStatus.expired));
      await tester.pump();

      expect(find.text('Code expired. Request a new code'), findsOneWidget);
      expect(codeField(tester).controller?.text, '12345');
    });

    testWidgets('keeps the typed code after too many tries', (tester) async {
      final states = StreamController<OtpState>();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: const OtpState());
      await pumpOtpView(tester);
      await tester.enterText(find.byType(TextField), '12345');

      states.add(const OtpState(status: OtpStatus.tooManyTries));
      await tester.pump();

      expect(find.text('Too many tries. Request a new code'), findsOneWidget);
      expect(codeField(tester).controller?.text, '12345');
    });

    testWidgets('goes to login with a message when locked out', (tester) async {
      final states = StreamController<OtpState>();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: const OtpState());
      tester.useSmallPhoneScreen();
      final router = GoRouter(
        initialLocation: AppRoutes.otp,
        routes: [
          GoRoute(
            path: AppRoutes.login,
            builder: (_, _) => const Scaffold(body: Text('login screen')),
          ),
          GoRoute(
            path: AppRoutes.otp,
            builder: (_, _) => BlocProvider<OtpCubit>.value(
              value: cubit,
              child: const OtpView(phone: phone),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );

      states.add(const OtpState(status: OtpStatus.lockedOut));
      await tester.pumpAndSettle();

      expect(find.text('login screen'), findsOneWidget);
      expect(find.text('Too many tries. Try again in 2 hours'), findsOneWidget);
    });

    testWidgets('keeps the phone number left to right', (tester) async {
      await pumpOtpView(tester);

      expect(
        find.text('We sent a 6-digit code to \u2066+20 10 1234 5678\u2069'),
        findsOneWidget,
      );
    });
  });
}
