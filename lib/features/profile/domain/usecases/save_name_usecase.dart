import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/profile/domain/entities/profile.dart';
import 'package:pocket_wallet/features/profile/domain/repos/profile_repository.dart';

class SaveNameUseCase {
  const SaveNameUseCase(this._repository);

  final ProfileRepository _repository;

  Future<ApiResult<Profile>> call(String name) =>
      _repository.saveName(name.trim());
}
