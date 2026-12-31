import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:pocket_wallet/features/profile/data/repos/local_profile_repository.dart';
import 'package:pocket_wallet/features/profile/domain/entities/profile.dart';

class _MockStorage extends Mock implements FlutterSecureStorage;

void main() {
  const phone = '+201012345678';
  const storage = FlutterSecureStorage();
  const auth = AuthLocalDataSource(storage);
  const repository = LocalProfileRepository(auth, storage);

  Future<Profile> profile() async =>
      (await repository.getProfile() as ApiSuccess<Profile>).data;

  setUp(
    () => FlutterSecureStorage.setMockInitialValues({'session_phone': phone}),
  );

  group('LocalProfileRepository', () {
    test('returns the logged-in phone with the default name', () async {
      final result = await profile();

      expect(result.phone, phone);
      expect(result.name, LocalProfileRepository.defaultName);
    });

    test('returns the new profile after saving a name', () async {
      final result = await repository.saveName('Sara');

      final saved = (result as ApiSuccess<Profile>).data;
      expect(saved.name, 'Sara');
      expect(saved.phone, phone);
    });

    test('remembers the saved name', () async {
      await repository.saveName('Sara');

      expect((await profile()).name, 'Sara');
    });

    test('keeps a separate name for each phone', () async {
      await repository.saveName('Sara');
      await auth.saveSession('+201198765432');

      expect((await profile()).name, LocalProfileRepository.defaultName);
    });

    test('rejects an empty name', () async {
      final result = await repository.saveName('');

      expect(result, isA<ApiFailure<Profile>>());
      expect((await profile()).name, LocalProfileRepository.defaultName);
    });

    test('fails without a session', () async {
      await auth.clearSession();

      expect(await repository.getProfile(), isA<ApiFailure<Profile>>());
      expect(await repository.saveName('Sara'), isA<ApiFailure<Profile>>());
    });

    test('returns a failure when storage fails', () async {
      final broken = _MockStorage();
      when(() => broken.read(key: any(named: 'key')))
          .thenThrow(PlatformException(code: 'broken'));
      final failing = LocalProfileRepository(
        AuthLocalDataSource(broken),
        broken,
      );

      expect(await failing.getProfile(), isA<ApiFailure<Profile>>());
      expect(await failing.saveName('Sara'), isA<ApiFailure<Profile>>());
    });
  });
}
