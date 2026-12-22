import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/app/app.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/screens/home_page.dart';

import '../../helpers/helpers.dart';

GoRouter get _router => getIt<GoRouter>();

String _currentPath() => _router.routeInformationProvider.value.uri.path;

void main() {
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    configureDependencies();
  });

  Future<void> logIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextField), '01012345678');
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456');
    await tester.pumpAndSettle();
  }

  Future<void> createPin(WidgetTester tester) async {
    await tester.tapPin('482915');
    await tester.pumpAndSettle();
    await tester.tapPin('482915');
    await tester.pumpAndSettle();
  }

  tearDown(getIt.reset);

  group('App', () {
    testWidgets('opens login when logged out', (tester) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      expect(_currentPath(), AppRoutes.login);
      expect(find.byType(HomePage), findsNothing);
    });

    testWidgets('opens the code screen after a code is sent', (tester) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '01012345678');
      await tester.tap(find.text('Send code'));
      await tester.pumpAndSettle();

      expect(_currentPath(), AppRoutes.otp);
    });

    testWidgets('opens create pin after the correct code', (tester) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '01012345678');
      await tester.tap(find.text('Send code'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '123456');
      await tester.pumpAndSettle();

      expect(_currentPath(), AppRoutes.createPin);
    });

    testWidgets('opens home after the PIN is created', (tester) async {
      tester.useSmallPhoneScreen();
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await logIn(tester);

      await createPin(tester);

      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('skips create pin when logging in again', (tester) async {
      tester.useSmallPhoneScreen();
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await logIn(tester);
      await createPin(tester);
      await tester.tap(find.byTooltip('Log out'));
      await tester.pumpAndSettle();

      await logIn(tester);

      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('opens home on start when a session is saved', (tester) async {
      FlutterSecureStorage.setMockInitialValues({
        'session_phone': '+201012345678',
      });
      await getIt<AuthCubit>().checkSession();

      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('sends the code screen to login without a phone', (
      tester,
    ) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      _router.go(AppRoutes.otp);
      await tester.pumpAndSettle();

      expect(_currentPath(), AppRoutes.login);
    });

    testWidgets('keeps a PIN-less user on create pin', (tester) async {
      getIt<AuthCubit>().codeVerified(hasPin: false);
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      _router.go(AppRoutes.home);
      await tester.pumpAndSettle();

      expect(_currentPath(), AppRoutes.createPin);
    });

    testWidgets('sends a logged-in user from login to home', (tester) async {
      getIt<AuthCubit>().codeVerified(hasPin: true);
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      _router.go(AppRoutes.login);
      await tester.pumpAndSettle();

      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('opens login after logout', (tester) async {
      getIt<AuthCubit>().codeVerified(hasPin: true);
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Log out'));
      await tester.pumpAndSettle();

      expect(_currentPath(), AppRoutes.login);
    });

    testWidgets('keeps a logged-out user away from home', (tester) async {
      getIt<AuthCubit>().codeVerified(hasPin: true);
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Log out'));
      await tester.pumpAndSettle();

      _router.go(AppRoutes.home);
      await tester.pumpAndSettle();

      expect(_currentPath(), AppRoutes.login);
    });

    testWidgets('uses the dark theme when the phone is in dark mode', (
      tester,
    ) async {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(Scaffold));
      expect(Theme.of(context).brightness, Brightness.dark);
    });

    testWidgets('shows the fake balance on home', (tester) async {
      getIt<AuthCubit>().codeVerified(hasPin: true);

      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      expect(find.text('1,250.50 EGP'), findsOneWidget);
    });
  });
}
