import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pocket_wallet/features/auth/presentation/widgets/code_input.dart';

import '../../../../helpers/helpers.dart';

void main() {
  group('CodeInput', () {
    testWidgets('keeps the digits left to right in RTL', (tester) async {
      final controller = TextEditingController(text: '12');
      addTearDown(controller.dispose);
      await tester.pumpApp(
        Scaffold(
          body: CodeInput(controller: controller, onChanged: (_) {}),
        ),
        textDirection: TextDirection.rtl,
      );

      expect(
        tester.getCenter(find.text('1')).dx,
        lessThan(tester.getCenter(find.text('2')).dx),
      );
    });
  });
}
