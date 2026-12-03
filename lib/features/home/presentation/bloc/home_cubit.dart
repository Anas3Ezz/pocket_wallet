import 'package:bloc/bloc.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/home/domain/usecases/get_home_data_usecase.dart';

part 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getHomeData) : super(const HomeLoading());

  final GetHomeDataUseCase _getHomeData;

  Future<void> load() async {
    if (isClosed) return;
    emit(const HomeLoading());
    final result = await _getHomeData();
    if (isClosed) return;
    emit(switch (result) {
      ApiSuccess(:final data) => HomeLoaded(data),
      ApiFailure(:final failure) => HomeError(failure),
    });
  }
}
