import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/features/auth/presentation/widgets/pin_pad.dart';

import '../../../../helpers/helpers.dart';

void main() {
  String? changed;

  Future<void> pumpPinPad(
    WidgetTester tester,
    String value, {
    bool enabled = true,
  }) {
    changed = null;
    tester.useSmallPhoneScreen();
    return tester.pumpApp(
      Scaffold(
        body: PinPad(
          value: value,
          enabled: enabled,
          onChanged: (pin) => changed = pin,
        ),
      ),
    );
  }

  group('PinPad', () {
    testWidgets('adds the tapped digit', (tester) async {
      await pumpPinPad(tester, '12');

      await tester.tap(find.text('7'));

      expect(changed, '127');
    });

    testWidgets('removes the last digit on backspace', (tester) async {
      await pumpPinPad(tester, '12');

      await tester.tap(find.byIcon(Icons.backspace_outlined));

      expect(changed, '1');
    });

    testWidgets('ignores digits once the PIN is full', (tester) async {
      await pumpPinPad(tester, '123456');

      await tester.tap(find.text('7'));

      expect(changed, isNull);
    });

    testWidgets('ignores taps when disabled', (tester) async {
      await pumpPinPad(tester, '', enabled: false);

      await tester.tap(find.text('7'));

      expect(changed, isNull);
    });
  });
}
