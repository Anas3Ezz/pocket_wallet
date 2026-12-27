import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pocket_wallet/core/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AppTheme', () {
    test('loads every font from the app without the internet', () async {
      AppTheme.light;

      await expectLater(GoogleFonts.pendingFonts(), completes);
    });
  });
}
