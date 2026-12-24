import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/features/auth/domain/validators/pin_validator.dart';

void main() {
  group('isStrongPin', () {
    test('accepts a 6-digit PIN with no pattern', () {
      expect(isStrongPin('482915'), isTrue);
    });

    test('accepts a PIN that is almost a sequence', () {
      expect(isStrongPin('123457'), isTrue);
    });

    test('rejects a PIN shorter than 6 digits', () {
      expect(isStrongPin('48291'), isFalse);
    });

    test('rejects a PIN longer than 6 digits', () {
      expect(isStrongPin('4829150'), isFalse);
    });

    test('rejects a PIN with letters', () {
      expect(isStrongPin('48291a'), isFalse);
    });

    test('rejects a PIN with all the same digit', () {
      expect(isStrongPin('111111'), isFalse);
    });

    test('rejects an ascending sequence', () {
      expect(isStrongPin('123456'), isFalse);
    });

    test('rejects an ascending sequence starting at 0', () {
      expect(isStrongPin('012345'), isFalse);
    });

    test('rejects a descending sequence', () {
      expect(isStrongPin('987654'), isFalse);
    });

    test('rejects a descending sequence ending at 0', () {
      expect(isStrongPin('543210'), isFalse);
    });
  });
}
