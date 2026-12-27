import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/features/auth/domain/entities/auth_status.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/home/domain/entities/account.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_amount.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/home_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/screens/home_view.dart';

import '../../../../helpers/helpers.dart';

class _MockHomeCubit extends MockCubit<HomeState> implements HomeCubit;

class _MockAuthCubit extends MockCubit<AuthState> implements AuthCubit;

void main() {
  late _MockHomeCubit cubit;
  late _MockAuthCubit authCubit;

  const loggedIn = AuthState(status: AuthStatus.authenticated);

  final account = Account(
    id: 'acc-1',
    holderName: 'Anas',
    phone: '01000000000',
    balance: Money.parse('1250.50'),
  );

  final moneyOut = Transaction(
    id: '1',
    type: TransactionType.moneyOut,
    amount: TransactionAmount(Money.parse('200')),
    counterparty: 'Ahmed',
    createdAt: DateTime(2026, 11, 22, 14, 5),
  );

  final moneyIn = Transaction(
    id: '2',
    type: TransactionType.moneyIn,
    amount: TransactionAmount(Money.parse('1500')),
    counterparty: 'Client A',
    createdAt: DateTime(2026, 11, 21, 9, 30),
  );

  setUp(() {
    cubit = _MockHomeCubit();
    authCubit = _MockAuthCubit();
    when(() => authCubit.state).thenReturn(loggedIn);
    when(() => authCubit.logout()).thenAnswer((_) async {});
    getIt.registerSingleton<AuthCubit>(authCubit);
  });

  tearDown(getIt.reset);

  Future<void> pumpHomeView(WidgetTester tester, HomeState state) {
    when(() => cubit.state).thenReturn(state);
    tester.useSmallPhoneScreen();
    return tester.pumpApp(
      BlocProvider<HomeCubit>.value(value: cubit, child: const HomeView()),
    );
  }

  group('HomeView', () {
    testWidgets('shows a progress indicator while loading', (tester) async {
      await pumpHomeView(tester, const HomeLoading());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows the formatted balance', (tester) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: const [])),
      );

      expect(find.text('1,250.50 EGP'), findsOneWidget);
    });

    testWidgets('shows money out with a minus sign', (tester) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: [moneyOut])),
      );

      expect(find.text('-200.00 EGP'), findsOneWidget);
    });

    testWidgets('shows who received money out', (tester) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: [moneyOut])),
      );

      expect(find.text('To: Ahmed'), findsOneWidget);
    });

    testWidgets('shows the transaction date and time', (tester) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: [moneyOut])),
      );

      expect(find.text('Nov 22 14:05'), findsOneWidget);
    });

    testWidgets('shows money in with a plus sign', (tester) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: [moneyIn])),
      );

      expect(find.text('+1,500.00 EGP'), findsOneWidget);
    });

    testWidgets('shows who sent money in', (tester) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: [moneyIn])),
      );

      expect(find.text('From: Client A'), findsOneWidget);
    });

    testWidgets('shows the empty state when there are no transactions', (
      tester,
    ) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: const [])),
      );

      expect(find.text('No transactions yet'), findsOneWidget);
    });

    testWidgets('disables send money until it is built', (tester) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: const [])),
      );

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('disables see all until it is built', (tester) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: const [])),
      );

      final button = tester.widget<TextButton>(
        find.widgetWithText(TextButton, 'See all'),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('shows a friendly error message', (tester) async {
      await pumpHomeView(tester, const HomeError(UnknownFailure()));

      expect(find.text('Something went wrong'), findsOneWidget);
    });

    testWidgets('shows a network error message', (tester) async {
      await pumpHomeView(tester, const HomeError(NetworkFailure()));

      expect(
        find.text('Check your internet connection and try again'),
        findsOneWidget,
      );
    });

    testWidgets('shows a server error message', (tester) async {
      await pumpHomeView(tester, const HomeError(ServerFailure()));

      expect(
        find.text('Our servers are having trouble, try again later'),
        findsOneWidget,
      );
    });

    testWidgets('reloads when try again is tapped', (tester) async {
      when(() => cubit.load()).thenAnswer((_) async {});
      await pumpHomeView(tester, const HomeError(UnknownFailure()));

      await tester.tap(find.text('Try again'));

      verify(() => cubit.load()).called(1);
    });

    testWidgets('logs out when log out is tapped', (tester) async {
      await pumpHomeView(tester, const HomeLoading());

      await tester.tap(find.byTooltip('Log out'));

      verify(() => authCubit.logout()).called(1);
    });

    testWidgets('shows no error for a plain logged-in update', (tester) async {
      final states = StreamController<AuthState>();
      addTearDown(states.close);
      whenListen(authCubit, states.stream, initialState: loggedIn);
      await pumpHomeView(tester, const HomeLoading());

      states.add(const AuthState(status: AuthStatus.authenticated));
      await tester.pump();

      expect(find.byType(SnackBar), findsNothing);
      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('shows an error when logout fails', (tester) async {
      final states = StreamController<AuthState>();
      addTearDown(states.close);
      whenListen(authCubit, states.stream, initialState: loggedIn);
      await pumpHomeView(tester, const HomeLoading());

      states.add(
        const AuthState(
          status: AuthStatus.authenticated,
          failure: UnknownFailure(),
        ),
      );
      await tester.pump();

      expect(find.text("Couldn't log out. Try again"), findsOneWidget);
    });

    testWidgets('shows the balance left to right in RTL', (tester) async {
      when(() => cubit.state).thenReturn(
        HomeLoaded((account: account, recentTransactions: const [])),
      );
      tester.useSmallPhoneScreen();
      await tester.pumpApp(
        BlocProvider<HomeCubit>.value(value: cubit, child: const HomeView()),
        textDirection: TextDirection.rtl,
      );

      expect(
        tester.widget<Text>(find.text('1,250.50 EGP')).textDirection,
        TextDirection.ltr,
      );
    });

    testWidgets('shows a transaction amount left to right in RTL', (
      tester,
    ) async {
      when(() => cubit.state).thenReturn(
        HomeLoaded((account: account, recentTransactions: [moneyOut])),
      );
      tester.useSmallPhoneScreen();
      await tester.pumpApp(
        BlocProvider<HomeCubit>.value(value: cubit, child: const HomeView()),
        textDirection: TextDirection.rtl,
      );

      expect(
        tester.widget<Text>(find.text('-200.00 EGP')).textDirection,
        TextDirection.ltr,
      );
    });

    testWidgets('shows a transaction in Arabic', (tester) async {
      when(() => cubit.state).thenReturn(
        HomeLoaded((account: account, recentTransactions: [moneyOut])),
      );
      tester.useSmallPhoneScreen();
      await tester.pumpApp(
        BlocProvider<HomeCubit>.value(value: cubit, child: const HomeView()),
        locale: const Locale('ar'),
      );

      expect(find.text('إلى: Ahmed'), findsOneWidget);
      expect(find.text('-٢٠٠٫٠٠ EGP'), findsOneWidget);
    });

    testWidgets('keeps 0-9 digits in Arabic dates', (tester) async {
      when(() => cubit.state).thenReturn(
        HomeLoaded((account: account, recentTransactions: [moneyOut])),
      );
      tester.useSmallPhoneScreen();
      await tester.pumpApp(
        BlocProvider<HomeCubit>.value(value: cubit, child: const HomeView()),
        locale: const Locale('ar'),
      );

      expect(find.text('22 نوفمبر 14:05'), findsOneWidget);
    });
  });
}
