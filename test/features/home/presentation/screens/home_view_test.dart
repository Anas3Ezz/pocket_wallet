import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/features/home/domain/entities/account.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/home_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/screens/home_view.dart';

import '../../../../helpers/helpers.dart';

class _MockHomeCubit extends MockCubit<HomeState> implements HomeCubit;

void main() {
  late _MockHomeCubit cubit;

  final account = Account(
    id: 'acc-1',
    holderName: 'Anas',
    phone: '01000000000',
    balance: Money.parse('1250.50'),
  );

  final moneyOut = Transaction(
    id: '1',
    type: TransactionType.moneyOut,
    amount: Money.parse('200'),
    counterparty: 'Ahmed',
    createdAt: DateTime(2026, 11, 22, 14, 5),
  );

  final moneyIn = Transaction(
    id: '2',
    type: TransactionType.moneyIn,
    amount: Money.parse('1500'),
    counterparty: 'Client A',
    createdAt: DateTime(2026, 11, 21, 9, 30),
  );

  setUp(() {
    cubit = _MockHomeCubit();
  });

  Future<void> pumpHomeView(WidgetTester tester, HomeState state) {
    when(() => cubit.state).thenReturn(state);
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

      expect(find.text('To: Ahmed'), findsOneWidget);
      expect(find.text('Nov 22, 14:05'), findsOneWidget);
      expect(find.text('-200.00 EGP'), findsOneWidget);
    });

    testWidgets('shows money in with a plus sign', (tester) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: [moneyIn])),
      );

      expect(find.text('From: Client A'), findsOneWidget);
      expect(find.text('+1,500.00 EGP'), findsOneWidget);
    });

    testWidgets('shows the empty state when there are no transactions', (
      tester,
    ) async {
      await pumpHomeView(
        tester,
        HomeLoaded((account: account, recentTransactions: const [])),
      );

      expect(find.text('No transactions yet'), findsOneWidget);
      expect(find.text('Your activity will show up here'), findsOneWidget);
    });

    testWidgets('shows the error message', (tester) async {
      await pumpHomeView(tester, const HomeError('Something went wrong'));

      expect(find.text('Something went wrong'), findsOneWidget);
    });

    testWidgets('reloads when try again is tapped', (tester) async {
      when(() => cubit.load()).thenAnswer((_) async {});
      await pumpHomeView(tester, const HomeError('Something went wrong'));

      await tester.tap(find.text('Try again'));

      verify(() => cubit.load()).called(1);
    });
  });
}
