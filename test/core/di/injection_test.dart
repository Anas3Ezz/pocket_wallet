import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/home_cubit.dart';

void main() {
  tearDown(getIt.reset);

  group('configureDependencies', () {
    test('can be called twice without throwing', () {
      configureDependencies();

      expect(configureDependencies, returnsNormally);
    });

    test('resolves a new HomeCubit each time', () {
      configureDependencies();

      expect(getIt<HomeCubit>(), isNot(same(getIt<HomeCubit>())));
    });

    test('resolves the same AuthCubit each time', () {
      configureDependencies();

      expect(getIt<AuthCubit>(), same(getIt<AuthCubit>()));
    });

    test('resolves the same GoRouter each time', () {
      configureDependencies();

      expect(getIt<GoRouter>(), same(getIt<GoRouter>()));
    });
  });
}
