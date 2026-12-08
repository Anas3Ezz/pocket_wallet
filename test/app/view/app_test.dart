import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/app/app.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/features/home/presentation/screens/home_page.dart';

void main() {
  setUp(configureDependencies);

  tearDown(getIt.reset);

  group('App', () {
    testWidgets('renders HomePage', (tester) async {
      await tester.pumpWidget(const App());
      expect(find.byType(HomePage), findsOneWidget);
    });

    testWidgets('shows the fake balance on Home', (tester) async {
      await tester.pumpWidget(const App());
      await tester.pump();
      expect(find.text('1,250.50 EGP'), findsOneWidget);
    });
  });
}
