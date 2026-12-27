import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/features/settings/domain/entities/app_language.dart';
import 'package:pocket_wallet/features/settings/presentation/bloc/locale_cubit.dart';

class MockLocaleCubit extends MockCubit<LocaleState> implements LocaleCubit {
  MockLocaleCubit() {
    when(() => state).thenReturn(const LocaleState());
    for (final language in AppLanguage.values) {
      when(() => changeLanguage(language)).thenAnswer((_) async {});
    }
  }
}
