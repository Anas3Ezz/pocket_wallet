import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/create_pin_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/screens/create_pin_view.dart';

import '../../../../helpers/helpers.dart';

class _MockCreatePinCubit extends MockCubit<CreatePinState>
    implements CreatePinCubit;

void main() {
  late _MockCreatePinCubit cubit;

  const confirming = CreatePinState(
    step: CreatePinStep.confirm,
    firstPin: '482915',
  );

  setUp(() {
    cubit = _MockCreatePinCubit();
    when(() => cubit.confirmPin(any())).thenAnswer((_) async {});
  });

  Future<void> pumpCreatePinView(
    WidgetTester tester, [
    CreatePinState state = const CreatePinState(),
  ]) {
    when(() => cubit.state).thenReturn(state);
    tester.useSmallPhoneScreen();
    return tester.pumpApp(
      BlocProvider<CreatePinCubit>.value(
        value: cubit,
        child: const CreatePinView(),
      ),
    );
  }

  group('CreatePinView', () {
    testWidgets('enters the PIN once 6 digits are typed', (tester) async {
      await pumpCreatePinView(tester);

      await tester.tapPin('482915');

      verify(() => cubit.enterPin('482915')).called(1);
    });

    testWidgets('confirms the PIN on the confirm step', (tester) async {
      await pumpCreatePinView(tester, confirming);

      await tester.tapPin('482915');

      verify(() => cubit.confirmPin('482915')).called(1);
    });

    testWidgets('asks for the PIN again on the confirm step', (tester) async {
      await pumpCreatePinView(tester, confirming);

      expect(find.text('Enter the same PIN again'), findsOneWidget);
    });

    testWidgets('shows the weak PIN message', (tester) async {
      await pumpCreatePinView(
        tester,
        const CreatePinState(status: CreatePinStatus.weakPin),
      );

      expect(
        find.text('This PIN is easy to guess. Choose another one'),
        findsOneWidget,
      );
    });

    testWidgets('shows the mismatch message', (tester) async {
      await pumpCreatePinView(
        tester,
        const CreatePinState(
          step: CreatePinStep.confirm,
          status: CreatePinStatus.mismatch,
        ),
      );

      expect(find.text("PINs don't match. Try again"), findsOneWidget);
    });

    testWidgets('shows the network error message', (tester) async {
      await pumpCreatePinView(
        tester,
        const CreatePinState(
          status: CreatePinStatus.error,
          failure: NetworkFailure(),
        ),
      );

      expect(
        find.text('Check your internet connection and try again'),
        findsOneWidget,
      );
    });

    testWidgets('shows the server error message', (tester) async {
      await pumpCreatePinView(
        tester,
        const CreatePinState(
          status: CreatePinStatus.error,
          failure: ServerFailure(),
        ),
      );

      expect(
        find.text('Our servers are having trouble, try again later'),
        findsOneWidget,
      );
    });

    testWidgets('shows the unknown error message', (tester) async {
      await pumpCreatePinView(
        tester,
        const CreatePinState(
          status: CreatePinStatus.error,
          failure: UnknownFailure(),
        ),
      );

      expect(find.text('Something went wrong'), findsOneWidget);
    });
  });
}
