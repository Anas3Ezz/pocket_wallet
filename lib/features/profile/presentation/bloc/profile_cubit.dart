import 'package:bloc/bloc.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/profile/domain/entities/profile.dart';
import 'package:pocket_wallet/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:pocket_wallet/features/profile/domain/usecases/save_name_usecase.dart';

part 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._getProfile, this._saveName)
    : super(const ProfileLoading());

  final GetProfileUseCase _getProfile;
  final SaveNameUseCase _saveName;

  Future<void> load() async {
    emit(const ProfileLoading());
    final result = await _getProfile();
    if (isClosed) return;
    emit(switch (result) {
      ApiSuccess(:final data) => ProfileLoaded(data),
      ApiFailure(:final failure) => ProfileError(failure),
    });
  }

  Future<void> saveName(String name) async {
    final current = state;
    if (current is! ProfileLoaded) return;
    final result = await _saveName(name);
    if (isClosed) return;
    emit(switch (result) {
      ApiSuccess(:final data) => ProfileLoaded(data),
      ApiFailure() => ProfileLoaded(current.profile, saveFailed: true),
    });
  }
}
