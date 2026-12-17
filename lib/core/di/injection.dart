import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:pocket_wallet/app/router/app_router.dart';
import 'package:pocket_wallet/features/auth/data/repos/fake_auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/save_pin_usecase.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/send_code_usecase.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/verify_code_usecase.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/auth_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/create_pin_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/login_cubit.dart';
import 'package:pocket_wallet/features/auth/presentation/bloc/otp_cubit.dart';
import 'package:pocket_wallet/features/home/data/repos/fake_home_repository.dart';
import 'package:pocket_wallet/features/home/domain/repos/home_repository.dart';
import 'package:pocket_wallet/features/home/domain/usecases/get_home_data_usecase.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/home_cubit.dart';

final GetIt getIt = GetIt.instance;

void configureDependencies() {
  if (getIt.isRegistered<HomeRepository>()) return;
  getIt
    ..registerLazySingleton<HomeRepository>(FakeHomeRepository.new)
    ..registerLazySingleton(() => GetHomeDataUseCase(getIt()))
    ..registerFactory(() => HomeCubit(getIt()))
    ..registerLazySingleton<AuthRepository>(FakeAuthRepository.new)
    ..registerLazySingleton(() => SendCodeUseCase(getIt()))
    ..registerLazySingleton(() => VerifyCodeUseCase(getIt()))
    ..registerLazySingleton(() => SavePinUseCase(getIt()))
    ..registerLazySingleton(AuthCubit.new)
    ..registerFactory(() => LoginCubit(getIt()))
    ..registerFactory(() => OtpCubit(getIt(), getIt()))
    ..registerFactory(() => CreatePinCubit(getIt()))
    ..registerLazySingleton<GoRouter>(
      () => createAppRouter(getIt()),
      dispose: (router) => router.dispose(),
    );
}
