import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_wallet/features/auth/data/datasources/auth_local_data_source.dart';

void main() {
  const phone = '+201012345678';

  late AuthLocalDataSource dataSource;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    dataSource = const AuthLocalDataSource(FlutterSecureStorage());
  });

  group('AuthLocalDataSource', () {
    test('has no PIN for a new phone', () async {
      expect(await dataSource.hasPin(phone), isFalse);
    });

    test('remembers the PIN for that phone only', () async {
      await dataSource.savePinFlag(phone);

      expect(await dataSource.hasPin(phone), isTrue);
      expect(await dataSource.hasPin('+201099999999'), isFalse);
    });

    test('has no session at first', () async {
      expect(await dataSource.hasSession(), isFalse);
    });

    test('remembers a saved session', () async {
      await dataSource.saveSession(phone);

      expect(await dataSource.hasSession(), isTrue);
    });

    test('returns the phone of the session', () async {
      await dataSource.saveSession(phone);

      expect(await dataSource.sessionPhone(), phone);
    });

    test('forgets the session when cleared', () async {
      await dataSource.saveSession(phone);

      await dataSource.clearSession();

      expect(await dataSource.hasSession(), isFalse);
    });

    test('keeps the PIN when the session is cleared', () async {
      await dataSource.savePinFlag(phone);
      await dataSource.saveSession(phone);

      await dataSource.clearSession();

      expect(await dataSource.hasPin(phone), isTrue);
    });
  });
}
