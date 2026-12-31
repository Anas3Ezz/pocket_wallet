import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/profile/domain/entities/profile.dart';
import 'package:pocket_wallet/features/profile/domain/repos/profile_repository.dart';
import 'package:pocket_wallet/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:pocket_wallet/features/profile/domain/usecases/save_name_usecase.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

void main() {
  late _MockProfileRepository repository;

  const result = ApiSuccess(Profile(name: 'Sara', phone: '+201012345678'));

  setUp(() => repository = _MockProfileRepository());

  test('GetProfileUseCase returns the result from the repository', () async {
    when(() => repository.getProfile()).thenAnswer((_) async => result);

    expect(await GetProfileUseCase(repository)(), same(result));
  });

  test('SaveNameUseCase saves the name without outer spaces', () async {
    when(() => repository.saveName('Sara')).thenAnswer((_) async => result);

    expect(await SaveNameUseCase(repository)('  Sara '), same(result));
  });
}
