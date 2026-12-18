import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:pocket_wallet/features/auth/data/repos/fake_auth_repository.dart';
import 'package:pocket_wallet/features/auth/domain/entities/send_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/verify_code_result.dart';

class _MockAuthLocalDataSource extends Mock implements AuthLocalDataSource;

T _dataOf<T>(ApiResult<T> result) => (result as ApiSuccess<T>).data;

Failure _failureOf<T>(ApiResult<T> result) => (result as ApiFailure<T>).failure;

void main() {
  const phone = '01012345678';
  const wrongCode = '000000';

  late DateTime now;
  late FakeAuthRepository repository;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    now = DateTime(2026, 12, 16, 10);
    repository = FakeAuthRepository(
      const AuthLocalDataSource(FlutterSecureStorage()),
      clock: () => now,
    );
  });

  Future<VerifyCodeResult> verify(String code) async =>
      _dataOf<VerifyCodeResult>(
        await repository.verifyCode(phone: phone, code: code),
      );

  Future<void> useAllCodes() async {
    for (var i = 0; i < FakeAuthRepository.maxCodes; i++) {
      await repository.sendCode(phone);
    }
  }

  Future<void> failCurrentCode() async {
    for (var i = 0; i < FakeAuthRepository.maxWrongTries; i++) {
      await verify(wrongCode);
    }
  }

  group('sendCode', () {
    test('sends a code to a valid number', () async {
      expect(_dataOf(await repository.sendCode(phone)), SendCodeResult.sent);
    });

    test('returns a network failure for the network error number', () async {
      final result = await repository.sendCode(
        FakeAuthRepository.networkErrorPhone,
      );

      expect(_failureOf(result), isA<NetworkFailure>());
    });

    test('returns a server failure for an invalid number', () async {
      expect(
        _failureOf(await repository.sendCode('123')),
        isA<ServerFailure>(),
      );
    });

    test(
      'locks the number when a code is requested after the last one',
      () async {
        await useAllCodes();

        expect(
          _dataOf(await repository.sendCode(phone)),
          SendCodeResult.lockedOut,
        );
      },
    );

    test('keeps the number locked in another format', () async {
      await useAllCodes();
      await repository.sendCode(phone);

      expect(
        _dataOf(await repository.sendCode('+201012345678')),
        SendCodeResult.lockedOut,
      );
    });

    test('keeps the number locked just before 2 hours', () async {
      await useAllCodes();
      await repository.sendCode(phone);
      now = now.add(const Duration(hours: 2) - const Duration(seconds: 1));

      expect(
        _dataOf(await repository.sendCode(phone)),
        SendCodeResult.lockedOut,
      );
    });

    test('unlocks the number after 2 hours', () async {
      await useAllCodes();
      await repository.sendCode(phone);
      now = now.add(const Duration(hours: 2));

      expect(_dataOf(await repository.sendCode(phone)), SendCodeResult.sent);
    });
  });

  group('verifyCode', () {
    test('returns pinRequired for the correct code', () async {
      await repository.sendCode(phone);

      expect(
        await verify(FakeAuthRepository.correctCode),
        VerifyCodeResult.pinRequired,
      );
    });

    test('returns wrongCode for a wrong code', () async {
      await repository.sendCode(phone);

      expect(await verify(wrongCode), VerifyCodeResult.wrongCode);
    });

    test('returns tooManyTries on the 5th wrong code', () async {
      await repository.sendCode(phone);
      for (var i = 0; i < FakeAuthRepository.maxWrongTries - 1; i++) {
        await verify(wrongCode);
      }

      expect(await verify(wrongCode), VerifyCodeResult.tooManyTries);
    });

    test('rejects the correct code after 5 wrong tries', () async {
      await repository.sendCode(phone);
      await failCurrentCode();

      expect(
        await verify(FakeAuthRepository.correctCode),
        VerifyCodeResult.tooManyTries,
      );
    });

    test('accepts the code at exactly 2 minutes', () async {
      await repository.sendCode(phone);
      now = now.add(const Duration(minutes: 2));

      expect(
        await verify(FakeAuthRepository.correctCode),
        VerifyCodeResult.pinRequired,
      );
    });

    test('returns expired after 2 minutes', () async {
      await repository.sendCode(phone);
      now = now.add(const Duration(minutes: 2, seconds: 1));

      expect(
        await verify(FakeAuthRepository.correctCode),
        VerifyCodeResult.expired,
      );
    });

    test('gives a new code fresh tries', () async {
      await repository.sendCode(phone);
      await failCurrentCode();
      await repository.sendCode(phone);

      expect(
        await verify(FakeAuthRepository.correctCode),
        VerifyCodeResult.pinRequired,
      );
    });

    test('locks the number when the last code gets 5 wrong tries', () async {
      await useAllCodes();
      await failCurrentCode();

      expect(
        _dataOf(await repository.sendCode(phone)),
        SendCodeResult.lockedOut,
      );
    });

    test('locks the number when the last code expires', () async {
      await useAllCodes();
      now = now.add(const Duration(minutes: 3));
      await verify(FakeAuthRepository.correctCode);
      now = now.add(const Duration(hours: 1));

      expect(
        _dataOf(await repository.sendCode(phone)),
        SendCodeResult.lockedOut,
      );
    });

    test('does not lock the number when an earlier code fails', () async {
      await repository.sendCode(phone);
      await failCurrentCode();

      expect(_dataOf(await repository.sendCode(phone)), SendCodeResult.sent);
    });

    test('returns a server failure when no code was sent', () async {
      final result = await repository.verifyCode(phone: phone, code: '123456');

      expect(_failureOf(result), isA<ServerFailure>());
    });
  });

  Future<void> verifyCorrectCode() async {
    await repository.sendCode(phone);
    await verify(FakeAuthRepository.correctCode);
  }

  group('savePin', () {
    test('saves a strong PIN after a verified code', () async {
      await verifyCorrectCode();

      expect(await repository.savePin('482915'), isA<ApiSuccess<void>>());
    });

    test('rejects a weak PIN', () async {
      await verifyCorrectCode();

      expect(
        _failureOf(await repository.savePin('123456')),
        isA<ServerFailure>(),
      );
    });

    test('rejects a PIN after logout', () async {
      await verifyCorrectCode();
      await repository.logout();

      expect(
        _failureOf(await repository.savePin('482915')),
        isA<ServerFailure>(),
      );
    });

    test('rejects a PIN for a phone that was not the last verified', () async {
      const otherPhone = '01099999999';
      await verifyCorrectCode();
      await repository.sendCode(otherPhone);
      await const AuthLocalDataSource(FlutterSecureStorage())
          .savePinFlag('+201099999999');

      await repository.verifyCode(
        phone: otherPhone,
        code: FakeAuthRepository.correctCode,
      );

      expect(
        _failureOf(await repository.savePin('482915')),
        isA<ServerFailure>(),
      );
    });

    test('rejects a PIN without a verified code', () async {
      expect(
        _failureOf(await repository.savePin('482915')),
        isA<ServerFailure>(),
      );
    });
  });

  group('session', () {
    test('has no session at first', () async {
      expect(_dataOf(await repository.hasSession()), isFalse);
    });

    test('starts a session when the PIN is saved', () async {
      await verifyCorrectCode();
      await repository.savePin('482915');

      expect(_dataOf(await repository.hasSession()), isTrue);
    });

    test('does not start a session before the PIN is saved', () async {
      await verifyCorrectCode();

      expect(_dataOf(await repository.hasSession()), isFalse);
    });

    test('ends the session on logout', () async {
      await verifyCorrectCode();
      await repository.savePin('482915');

      await repository.logout();

      expect(_dataOf(await repository.hasSession()), isFalse);
    });

    test('authenticates a phone that already has a PIN', () async {
      await verifyCorrectCode();
      await repository.savePin('482915');
      await repository.logout();

      await repository.sendCode(phone);

      expect(
        await verify(FakeAuthRepository.correctCode),
        VerifyCodeResult.authenticated,
      );
      expect(_dataOf(await repository.hasSession()), isTrue);
    });
  });

  group('storage errors', () {
    late _MockAuthLocalDataSource local;

    setUp(() {
      local = _MockAuthLocalDataSource();
      repository = FakeAuthRepository(local, clock: () => now);
    });

    test('returns an unknown failure when reading the session fails', () async {
      when(local.hasSession).thenThrow(PlatformException(code: 'error'));

      expect(_failureOf(await repository.hasSession()), isA<UnknownFailure>());
    });

    test('returns an unknown failure when logout fails', () async {
      when(local.clearSession).thenThrow(PlatformException(code: 'error'));

      expect(_failureOf(await repository.logout()), isA<UnknownFailure>());
    });

    test('returns an unknown failure when saving the PIN fails', () async {
      when(() => local.hasPin(any())).thenAnswer((_) async => false);
      when(() => local.savePinFlag(any()))
          .thenThrow(PlatformException(code: 'error'));
      await repository.sendCode(phone);
      await repository.verifyCode(
        phone: phone,
        code: FakeAuthRepository.correctCode,
      );

      expect(
        _failureOf(await repository.savePin('482915')),
        isA<UnknownFailure>(),
      );
    });

    test('returns an unknown failure when the PIN check fails', () async {
      when(() => local.hasPin(any()))
          .thenThrow(PlatformException(code: 'error'));
      await repository.sendCode(phone);

      final result = await repository.verifyCode(
        phone: phone,
        code: FakeAuthRepository.correctCode,
      );

      expect(_failureOf(result), isA<UnknownFailure>());
    });
  });
}
