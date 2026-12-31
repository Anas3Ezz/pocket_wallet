import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/core/phone/phone_formatter.dart';

void main() {
  test('formatPhone groups the number and keeps it left to right', () {
    expect(formatPhone('+201012345678'), '\u2066+20 10 1234 5678\u2069');
  });
}
