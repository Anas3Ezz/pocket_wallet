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
    final next = await _fetch();
    if (isClosed) return;
    emit(next);
  }

  Future<HomeState> _fetch() async {
    try {
      final result = await _getHomeData();
      return switch (result) {
        ApiSuccess(:final data) => HomeLoaded(data),
        ApiFailure(:final failure) => HomeError(failure),
      };
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      return const HomeError(UnknownFailure());
    }
  }
}
