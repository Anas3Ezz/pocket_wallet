import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/core/theme/app_theme.dart';

void main() {
  test('AppTheme uses Inter with an Arabic fallback', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      final style = theme.textTheme.bodyMedium!;

      expect(style.fontFamily, 'Inter');
      expect(style.fontFamilyFallback, ['IBMPlexSansArabic']);
    }
  });
}
