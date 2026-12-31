import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:pocket_wallet/app/router/app_router.dart';
import 'package:pocket_wallet/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:pocket_wallet/features/auth/data/repos/fake_auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/logout_usecase.dart';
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
import 'package:pocket_wallet/features/home/domain/usecases/get_transactions_usecase.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/home_cubit.dart';
import 'package:pocket_wallet/features/home/presentation/bloc/transactions_cubit.dart';
import 'package:pocket_wallet/features/profile/data/repos/local_profile_repository.dart';
import 'package:pocket_wallet/features/profile/domain/repos/profile_repository.dart';
import 'package:pocket_wallet/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:pocket_wallet/features/profile/domain/usecases/save_name_usecase.dart';
import 'package:pocket_wallet/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:pocket_wallet/features/settings/data/repos/local_settings_repository.dart';
import 'package:pocket_wallet/features/settings/domain/repos/settings_repository.dart';
import 'package:pocket_wallet/features/settings/domain/usecases/get_language_usecase.dart';
import 'package:pocket_wallet/features/settings/domain/usecases/save_language_usecase.dart';
import 'package:pocket_wallet/features/settings/presentation/bloc/locale_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

final GetIt getIt = GetIt.instance;

void configureDependencies() {
  if (getIt.isRegistered<HomeRepository>()) return;
  getIt
    ..registerLazySingleton<HomeRepository>(FakeHomeRepository.new)
    ..registerLazySingleton(() => GetHomeDataUseCase(getIt()))
    ..registerFactory(() => HomeCubit(getIt()))
    ..registerLazySingleton(() => GetTransactionsUseCase(getIt()))
    ..registerFactory(() => TransactionsCubit(getIt()))
    ..registerLazySingleton(
      () => const FlutterSecureStorage(
        iOptions: IOSOptions(
          accessibility: KeychainAccessibility.first_unlock_this_device,
        ),
      ),
    )
    ..registerLazySingleton(() => AuthLocalDataSource(getIt()))
    ..registerLazySingleton<AuthRepository>(() => FakeAuthRepository(getIt()))
    ..registerLazySingleton(() => SendCodeUseCase(getIt()))
    ..registerLazySingleton(() => VerifyCodeUseCase(getIt()))
    ..registerLazySingleton(() => SavePinUseCase(getIt()))
    ..registerLazySingleton(() => CheckSessionUseCase(getIt()))
    ..registerLazySingleton(() => LogoutUseCase(getIt()))
    ..registerLazySingleton(() => AuthCubit(getIt(), getIt()))
    ..registerFactory(() => LoginCubit(getIt()))
    ..registerFactory(() => OtpCubit(getIt(), getIt()))
    ..registerFactory(() => CreatePinCubit(getIt()))
    ..registerLazySingleton<ProfileRepository>(
      () => LocalProfileRepository(getIt(), getIt()),
    )
    ..registerLazySingleton(() => GetProfileUseCase(getIt()))
    ..registerLazySingleton(() => SaveNameUseCase(getIt()))
    ..registerFactory(() => ProfileCubit(getIt(), getIt()))
    ..registerLazySingleton(SharedPreferencesAsync.new)
    ..registerLazySingleton<SettingsRepository>(
      () => LocalSettingsRepository(getIt()),
    )
    ..registerLazySingleton(() => GetLanguageUseCase(getIt()))
    ..registerLazySingleton(() => SaveLanguageUseCase(getIt()))
    ..registerLazySingleton(() => LocaleCubit(getIt(), getIt()))
    ..registerLazySingleton<GoRouter>(
      () => createAppRouter(getIt()),
      dispose: (router) => router.dispose(),
    );
}
