import 'package:bloc/bloc.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/domain/usecases/get_language_usecase.dart';
import 'package:pocket_wallet/features/settings/domain/usecases/save_language_usecase.dart';

part 'locale_state.dart';

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._getLanguage, this._saveLanguage)
    : super(const LocaleState());

  final GetLanguageUseCase _getLanguage;
  final SaveLanguageUseCase _saveLanguage;

  Future<void> loadLanguage() async {
    final result = await _getLanguage();
    if (result case ApiSuccess(data: final language?)) {
      emit(LocaleState(language: language));
    }
  }

  Future<void> changeLanguage(AppLanguage language) async {
    emit(LocaleState(language: language));
    final result = await _saveLanguage(language);
    if (result case ApiFailure(:final failure)) {
      emit(LocaleState(language: state.language, failure: failure));
    }
  }
}
