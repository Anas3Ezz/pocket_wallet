import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/app/app.dart';
import 'package:pocket_wallet/app/router/app_routes.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/screens/home_page.dart';
import 'package:pocket_wallet/features/settings/presentation/bloc/locale_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/helpers.dart';

class _MockPreferences extends Mock implements SharedPreferencesAsync;

GoRouter get _router => getIt<GoRouter>();

String _currentPath() => _router.routeInformationProvider.value.uri.path;

void main() {
  late _MockPreferences preferences;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    configureDependencies();
    preferences = _MockPreferences();
    when(() => preferences.setString(any(), any())).thenAnswer((_) async {});
    await getIt.unregister<SharedPreferencesAsync>();
    getIt.registerSingleton<SharedPreferencesAsync>(preferences);
  });

  Future<void> logIn(
    WidgetTester tester, {
    String phone = '01012345678',
  }) async {
    await tester.enterText(find.byType(TextField), phone);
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

  Future<void> logOut(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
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
      await logOut(tester);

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

      await logOut(tester);

      expect(_currentPath(), AppRoutes.login);
    });

    testWidgets('keeps a logged-out user away from home', (tester) async {
      getIt<AuthCubit>().codeVerified(hasPin: true);
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await logOut(tester);

      _router.go(AppRoutes.home);
      await tester.pumpAndSettle();

      expect(_currentPath(), AppRoutes.login);
    });

    testWidgets('opens all transactions from see all', (tester) async {
      getIt<AuthCubit>().codeVerified(hasPin: true);
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();

      expect(_currentPath(), AppRoutes.transactions);
      expect(find.widgetWithText(AppBar, 'Transactions'), findsOneWidget);
      expect(find.text('To: Ahmed'), findsOneWidget);
    });

    testWidgets('returns home from the transactions tab', (tester) async {
      getIt<AuthCubit>().codeVerified(hasPin: true);
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();

      expect(_currentPath(), AppRoutes.home);
    });

    testWidgets('keeps the scroll position when switching tabs', (
      tester,
    ) async {
      getIt<AuthCubit>().codeVerified(hasPin: true);
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transactions'));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      expect(find.text('To: Ahmed'), findsNothing);

      await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Transactions'));
      await tester.pumpAndSettle();

      expect(find.text('To: Ahmed'), findsNothing);
    });

    testWidgets('keeps an edited name after logging in again', (tester) async {
      tester.useSmallPhoneScreen();
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await logIn(tester);
      await createPin(tester);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Edit name'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Sara Ahmed');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      await logOut(tester);

      await logIn(tester);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
      await tester.pumpAndSettle();

      expect(find.text('Sara Ahmed'), findsOneWidget);
    });

    testWidgets('shows the new phone after logging in with another number', (
      tester,
    ) async {
      tester.useSmallPhoneScreen();
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await logIn(tester);
      await createPin(tester);
      await logOut(tester);

      await logIn(tester, phone: '01198765432');
      await createPin(tester);
      await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
      await tester.pumpAndSettle();

      expect(find.textContaining('+20 11 9876 5432'), findsOneWidget);
    });

    testWidgets('loads every transaction while scrolling', (tester) async {
      getIt<AuthCubit>().codeVerified(hasPin: true);
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(
        find.text('+455.00 EGP'),
        300,
        scrollable: find.byType(Scrollable).last,
      );

      expect(find.text('+455.00 EGP'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('keeps a logged-out user away from the transactions', (
      tester,
    ) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      _router.go(AppRoutes.transactions);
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

    testWidgets('switches login to Arabic and right to left', (tester) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();

      final title = find.text('مرحبًا بك في Pocket Wallet');
      expect(title, findsOneWidget);
      expect(Directionality.of(tester.element(title)), TextDirection.rtl);
    });

    testWidgets('switches the language from profile and back', (tester) async {
      getIt<AuthCubit>().codeVerified(hasPin: true);
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(NavigationDestination, 'Profile'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'الملف الشخصي'), findsOneWidget);

      await tester.tap(find.text('English'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppBar, 'Profile'), findsOneWidget);
    });

    for (final tab in ['Transactions', 'Profile']) {
      testWidgets('system back on $tab returns home', (tester) async {
        getIt<AuthCubit>().codeVerified(hasPin: true);
        await tester.pumpWidget(const App());
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(NavigationDestination, tab));
        await tester.pumpAndSettle();

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        expect(_currentPath(), AppRoutes.home);
      });
    }

    testWidgets('saves the chosen language', (tester) async {
      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      await tester.tap(find.text('العربية'));
      await tester.pumpAndSettle();

      verify(() => preferences.setString('language', 'ar')).called(1);
    });

    testWidgets('opens in the saved language', (tester) async {
      when(() => preferences.getString('language'))
          .thenAnswer((_) async => 'ar');
      await getIt<LocaleCubit>().loadLanguage();

      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      expect(find.text('إرسال الرمز'), findsOneWidget);
    });

    testWidgets('follows an Arabic phone when nothing is saved', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = const [Locale('ar', 'EG')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      expect(find.text('إرسال الرمز'), findsOneWidget);
    });

    testWidgets('uses English when the phone language is not supported', (
      tester,
    ) async {
      tester.platformDispatcher.localesTestValue = const [Locale('fr')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);

      await tester.pumpWidget(const App());
      await tester.pumpAndSettle();

      expect(find.text('Send code'), findsOneWidget);
    });
  });
}
