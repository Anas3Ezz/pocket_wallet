import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/app/app.dart';
import 'package:pocket_wallet/bootstrap.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPreferences extends Mock implements SharedPreferencesAsync;

class _TestCubit() extends Cubit<int> {
  this : super(0);

  void change() => emit(1);

  void fail() => addError(Exception('failed'));
}

void main() {
  late _MockPreferences preferences;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    configureDependencies();
    preferences = _MockPreferences();
    when(() => preferences.getString(any())).thenAnswer((_) async => null);
    await getIt.unregister<SharedPreferencesAsync>();
    getIt.registerSingleton<SharedPreferencesAsync>(preferences);
  });

  tearDown(getIt.reset);

  Future<void> start(WidgetTester tester) async {
    final onError = FlutterError.onError;
    final observer = Bloc.observer;
    addTearDown(() => Bloc.observer = observer);
    try {
      await bootstrap(() => const App());
      FlutterError.onError!(FlutterErrorDetails(exception: Exception('test')));
    } finally {
      FlutterError.onError = onError;
    }
    await tester.pumpAndSettle();
  }

  group('bootstrap', () {
    testWidgets('opens in the saved language', (tester) async {
      when(() => preferences.getString(any())).thenAnswer((_) async => 'ar');

      await start(tester);

      expect(find.text('English'), findsOneWidget);
    });

    testWidgets('opens in English when no language is saved', (tester) async {
      await start(tester);

      expect(find.text('العربية'), findsOneWidget);
    });

    testWidgets('still opens when reading the language throws', (tester) async {
      when(() => preferences.getString(any())).thenThrow(StateError('broken'));

      await start(tester);

      expect(find.text('العربية'), findsOneWidget);
    });

    testWidgets('logs cubit changes and errors without crashing', (
      tester,
    ) async {
      await start(tester);
      final cubit = _TestCubit()
        ..change()
        ..fail();
      addTearDown(cubit.close);

      expect(cubit.state, 1);
    });
  });
}
