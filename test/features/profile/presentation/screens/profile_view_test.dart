import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/features/auth/domain/entities/auth_status.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/profile/domain/entities/profile.dart';
import 'package:pocket_wallet/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:pocket_wallet/features/profile/presentation/screens/profile_view.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/presentation/bloc/locale_cubit.dart';

import '../../../../helpers/helpers.dart';

class _MockProfileCubit extends MockCubit<ProfileState> implements ProfileCubit;

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit;

void main() {
  late _MockProfileCubit cubit;
  late _MockAuthCubit authCubit;
  late MockLocaleCubit localeCubit;

  const loggedIn = AuthState(status: AuthStatus.authenticated);
  const loaded = ProfileLoaded(
    Profile(name: 'Sara Ahmed', phone: '+201012345678'),
  );

  setUp(() {
    cubit = _MockProfileCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.saveName(any())).thenAnswer((_) async {});
    authCubit = _MockAuthCubit();
    when(() => authCubit.state).thenReturn(loggedIn);
    when(() => authCubit.logout()).thenAnswer((_) async {});
    getIt.registerSingleton<AuthCubit>(authCubit);
    localeCubit = MockLocaleCubit();
  });

  tearDown(getIt.reset);

  Future<void> pumpView(
    WidgetTester tester, {
    ProfileState state = loaded,
    Locale? locale,
  }) {
    when(() => cubit.state).thenReturn(state);
    tester.useSmallPhoneScreen();
    return tester.pumpApp(
      BlocProvider<ProfileCubit>.value(
        value: cubit,
        child: const ProfileView(),
      ),
      locale: locale,
      localeCubit: localeCubit,
    );
  }

  Future<void> openDialog(WidgetTester tester, Finder button) async {
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  group('ProfileView', () {
    testWidgets('shows the initials, name and phone', (tester) async {
      await pumpView(tester);

      expect(find.text('S\u200CA'), findsOneWidget);
      expect(find.text('Sara Ahmed'), findsOneWidget);
      expect(find.text('\u2066+20 10 1234 5678\u2069'), findsOneWidget);
    });

    testWidgets('shows a progress indicator while loading', (tester) async {
      await pumpView(tester, state: const ProfileLoading());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('reloads when try again is tapped', (tester) async {
      await pumpView(tester, state: const ProfileError(UnknownFailure()));

      await tester.tap(find.text('Try again'));

      verify(() => cubit.load()).called(1);
    });

    testWidgets('keeps log out available after an error', (tester) async {
      await pumpView(tester, state: const ProfileError(UnknownFailure()));

      expect(find.text('Log out'), findsOneWidget);
    });

    testWidgets('saves an edited name', (tester) async {
      await pumpView(tester);
      await openDialog(tester, find.byTooltip('Edit name'));

      await tester.enterText(find.byType(TextField), 'Mona');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      verify(() => cubit.saveName('Mona')).called(1);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('saves nothing when the edit is cancelled', (tester) async {
      await pumpView(tester);
      await openDialog(tester, find.byTooltip('Edit name'));

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(() => cubit.saveName(any()));
    });

    testWidgets('disables save for a blank name', (tester) async {
      await pumpView(tester);
      await openDialog(tester, find.byTooltip('Edit name'));

      await tester.enterText(find.byType(TextField), '   ');
      await tester.pump();

      final save = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Save'),
      );
      expect(save.onPressed, isNull);
    });

    testWidgets('shows a message when saving the name fails', (tester) async {
      final states = StreamController<ProfileState>();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: loaded);
      await pumpView(tester);

      states.add(ProfileLoaded(loaded.profile, saveFailed: true));
      await tester.pump();

      expect(find.text("Couldn't save your name. Try again"), findsOneWidget);
    });

    testWidgets('changes the language', (tester) async {
      await pumpView(tester);

      await tester.tap(find.text('العربية'));

      verify(() => localeCubit.changeLanguage(AppLanguage.ar)).called(1);
    });

    testWidgets('shows no message when the language is saved', (tester) async {
      final states = StreamController<LocaleState>();
      addTearDown(states.close);
      whenListen(localeCubit, states.stream, initialState: const LocaleState());
      await pumpView(tester);

      states.add(const LocaleState(language: AppLanguage.ar));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('shows a message when saving the language fails', (
      tester,
    ) async {
      final states = StreamController<LocaleState>();
      addTearDown(states.close);
      whenListen(localeCubit, states.stream, initialState: const LocaleState());
      await pumpView(tester);

      states.add(const LocaleState(failure: UnknownFailure()));
      await tester.pump();
      expect(
        find.text("Couldn't save your language. Try again"),
        findsOneWidget,
      );
    });

    testWidgets('logs out after confirming', (tester) async {
      await pumpView(tester);
      await openDialog(tester, find.text('Log out'));
      verifyNever(() => authCubit.logout());

      await tester.tap(find.widgetWithText(FilledButton, 'Log out'));
      await tester.pumpAndSettle();

      verify(() => authCubit.logout()).called(1);
    });

    testWidgets('stacks the log out buttons for large text', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpView(tester);
      await openDialog(tester, find.text('Log out'));

      final cancel = tester.getRect(find.widgetWithText(TextButton, 'Cancel'));
      final logOut = tester.getRect(
        find.widgetWithText(FilledButton, 'Log out'),
      );
      expect(cancel.overlaps(logOut), isFalse);
      expect(cancel.bottom, lessThanOrEqualTo(logOut.top));
    });

    testWidgets('stays logged in when log out is cancelled', (tester) async {
      await pumpView(tester);
      await openDialog(tester, find.text('Log out'));

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      verifyNever(() => authCubit.logout());
    });

    testWidgets('shows no message for a plain logged-in update', (
      tester,
    ) async {
      final states = StreamController<AuthState>();
      addTearDown(states.close);
      whenListen(authCubit, states.stream, initialState: loggedIn);
      await pumpView(tester);

      states.add(loggedIn);
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('edits the name in landscape with the keyboard open', (
      tester,
    ) async {
      await pumpView(tester);
      tester.view
        ..physicalSize = const Size(2532, 1170)
        ..viewInsets = const FakeViewPadding(bottom: 630);
      await tester.pumpAndSettle();
      await openDialog(tester, find.byTooltip('Edit name'));

      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(TextField)).height, greaterThan(40));
    });

    testWidgets('shows a message when logging out fails', (tester) async {
      final states = StreamController<AuthState>();
      addTearDown(states.close);
      whenListen(authCubit, states.stream, initialState: loggedIn);
      await pumpView(tester);

      states.add(
        const AuthState(
          status: AuthStatus.authenticated,
          failure: UnknownFailure(),
        ),
      );
      await tester.pump();

      expect(find.text("Couldn't log out. Try again"), findsOneWidget);
    });

    testWidgets('shows Arabic from right to left', (tester) async {
      await pumpView(tester, locale: const Locale('ar'));

      final title = find.text('الملف الشخصي');
      expect(title, findsOneWidget);
      expect(Directionality.of(tester.element(title)), TextDirection.rtl);
    });
  });
}
