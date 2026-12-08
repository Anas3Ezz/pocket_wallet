import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/core/di/injection.dart';
import 'package:pocket_wallet/features/home/presentation/screens/home_page.dart';
import 'package:pocket_wallet/features/home/presentation/screens/home_view.dart';

import '../../../../helpers/helpers.dart';

void main() {
  setUp(configureDependencies);

  tearDown(getIt.reset);

  group('HomePage', () {
    testWidgets('renders HomeView', (tester) async {
      await tester.pumpApp(const HomePage());

      expect(find.byType(HomeView), findsOneWidget);
    });

    testWidgets('loads the home data on start', (tester) async {
      await tester.pumpApp(const HomePage());
      await tester.pump();

      expect(find.text('1,250.50 EGP'), findsOneWidget);
    });
  });
}
