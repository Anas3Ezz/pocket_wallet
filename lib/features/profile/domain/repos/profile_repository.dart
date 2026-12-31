import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/profile/domain/entities/profile.dart';

abstract interface class ProfileRepository {
  Future<ApiResult<Profile>> getProfile();

  Future<ApiResult<Profile>> saveName(String name);
}
