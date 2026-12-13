import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/features/auth/domain/validators/phone_validator.dart';

void main() {
  group('normalizePhone', () {
    test('accepts the local format with a leading 0', () {
      expect(normalizePhone('01012345678'), '+201012345678');
    });

    test('accepts the international format with +20', () {
      expect(normalizePhone('+201012345678'), '+201012345678');
    });

    test('accepts 10 digits without a prefix', () {
      expect(normalizePhone('1012345678'), '+201012345678');
    });

    test('accepts the 011, 012 and 015 prefixes', () {
      expect(normalizePhone('01112345678'), '+201112345678');
      expect(normalizePhone('01212345678'), '+201212345678');
      expect(normalizePhone('01512345678'), '+201512345678');
    });

    test('rejects an unknown prefix', () {
      expect(normalizePhone('01312345678'), isNull);
    });

    test('rejects a number that is too short', () {
      expect(normalizePhone('0101234567'), isNull);
    });

    test('rejects a number that is too long', () {
      expect(normalizePhone('010123456789'), isNull);
    });

    test('rejects a number with letters', () {
      expect(normalizePhone('0101234567a'), isNull);
    });

    test('rejects an empty input', () {
      expect(normalizePhone(''), isNull);
    });
  });
}
