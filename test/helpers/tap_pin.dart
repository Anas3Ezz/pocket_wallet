import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

extension TapPin on WidgetTester {
  void useSmallPhoneScreen() {
    view
      ..physicalSize = const Size(960, 1704)
      ..devicePixelRatio = 3;
    addTearDown(view.reset);
  }

  Future<void> tapPin(String pin) async {
    for (final digit in pin.split('')) {
      await tap(find.text(digit));
      await pump();
    }
  }
}
