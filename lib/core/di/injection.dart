import 'package:get_it/get_it.dart';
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
    ..registerFactory(() => HomeCubit(getIt()));
}
