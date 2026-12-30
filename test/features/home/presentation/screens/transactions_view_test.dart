import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_amount.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction_type.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/transactions_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/screens/transactions_view.dart';

import '../../../../helpers/helpers.dart';

class _MockTransactionsCubit extends MockCubit<TransactionsState>
    implements TransactionsCubit;

void main() {
  late _MockTransactionsCubit cubit;

  List<Transaction> rows(int count) => [
    for (var i = 0; i < count; i++)
      Transaction(
        id: '$i',
        type: TransactionType.moneyOut,
        amount: TransactionAmount(Money.parse('200')),
        counterparty: 'Person $i',
        createdAt: DateTime(2026, 11, 22, 14, 5),
      ),
  ];

  setUp(() {
    cubit = _MockTransactionsCubit();
    when(() => cubit.load()).thenAnswer((_) async {});
    when(() => cubit.loadMore()).thenAnswer((_) async {});
    when(() => cubit.retryLoadMore()).thenAnswer((_) async {});
  });

  Future<void> pumpView(
    WidgetTester tester,
    TransactionsState state, {
    Locale? locale,
  }) {
    when(() => cubit.state).thenReturn(state);
    tester.useSmallPhoneScreen();
    return tester.pumpApp(
      BlocProvider<TransactionsCubit>.value(
        value: cubit,
        child: const TransactionsView(),
      ),
      locale: locale,
    );
  }

  group('TransactionsView', () {
    testWidgets('shows a progress indicator while loading', (tester) async {
      await pumpView(tester, const TransactionsLoading());

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows the transactions', (tester) async {
      await pumpView(tester, TransactionsLoaded(rows(2), hasMore: false));

      expect(find.text('To: Person 0'), findsOneWidget);
      expect(find.text('To: Person 1'), findsOneWidget);
    });

    testWidgets('shows the empty state', (tester) async {
      await pumpView(tester, const TransactionsLoaded([], hasMore: false));

      expect(find.text('No transactions yet'), findsOneWidget);
    });

    testWidgets('reloads when try again is tapped after an error', (
      tester,
    ) async {
      await pumpView(tester, const TransactionsError(NetworkFailure()));

      await tester.tap(find.text('Try again'));

      verify(() => cubit.load()).called(1);
    });

    testWidgets('loads more when scrolled close to the end', (tester) async {
      await pumpView(tester, TransactionsLoaded(rows(20), hasMore: true));

      await tester.drag(find.byType(ListView), const Offset(0, -4000));

      verify(() => cubit.loadMore()).called(greaterThan(0));
    });

    testWidgets('does not load more near the top', (tester) async {
      await pumpView(tester, TransactionsLoaded(rows(20), hasMore: true));

      await tester.drag(find.byType(ListView), const Offset(0, -100));

      verifyNever(() => cubit.loadMore());
    });

    testWidgets('shows a spinner under the rows when there is more', (
      tester,
    ) async {
      await pumpView(tester, TransactionsLoaded(rows(1), hasMore: true));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows no spinner on the last page', (tester) async {
      await pumpView(tester, TransactionsLoaded(rows(1), hasMore: false));

      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('retries under the rows after loading more fails', (
      tester,
    ) async {
      await pumpView(
        tester,
        TransactionsLoaded(rows(1), hasMore: true, loadMoreFailed: true),
      );
      expect(find.text('To: Person 0'), findsOneWidget);

      await tester.tap(find.text('Try again'));

      verify(() => cubit.retryLoadMore()).called(1);
    });

    testWidgets('shows Arabic from right to left', (tester) async {
      await pumpView(
        tester,
        TransactionsLoaded(rows(1), hasMore: false),
        locale: const Locale('ar'),
      );

      final title = find.text('المعاملات');
      expect(title, findsOneWidget);
      expect(Directionality.of(tester.element(title)), TextDirection.rtl);
      expect(find.text('-٢٠٠٫٠٠ EGP'), findsOneWidget);
    });
  });
}
