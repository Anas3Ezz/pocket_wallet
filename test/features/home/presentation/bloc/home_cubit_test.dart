import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/money/money.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/entities/account.dart';
import 'package:pocket_wallet/features/home/domain/entities/transaction.dart';
import 'package:pocket_wallet/features/home/domain/usecases/get_home_data_usecase.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/home_cubit.dart';

class _MockGetHomeDataUseCase extends Mock implements GetHomeDataUseCase;

void main() {
  late _MockGetHomeDataUseCase getHomeData;

  final data = (
    account: Account(
      id: 'acc-1',
      holderName: 'Anas',
      phone: '01000000000',
      balance: Money.parse('1250.50'),
    ),
    recentTransactions: const <Transaction>[],
  );

  setUp(() {
    getHomeData = _MockGetHomeDataUseCase();
  });

  group('HomeCubit', () {
    test('initial state is loading', () {
      expect(HomeCubit(getHomeData).state, isA<HomeLoading>());
    });

    blocTest<HomeCubit, HomeState>(
      'emits [loading, loaded] when the use case succeeds',
      setUp: () =>
          when(() => getHomeData()).thenAnswer((_) async => ApiSuccess(data)),
      build: () => HomeCubit(getHomeData),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<HomeLoading>(),
        isA<HomeLoaded>().having((s) => s.data, 'data', data),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'emits [loading, error] when the use case fails',
      setUp: () =>
          when(() => getHomeData())
              .thenAnswer((_) async => const ApiFailure(Failure('error'))),
      build: () => HomeCubit(getHomeData),
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<HomeLoading>(),
        isA<HomeError>().having((s) => s.message, 'message', 'error'),
      ],
    );
  });
}
