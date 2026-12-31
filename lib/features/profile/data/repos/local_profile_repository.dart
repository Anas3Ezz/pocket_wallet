import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/data/datasources/auth_local_data_source.dart';
import 'package:pocket_wallet/features/profile/domain/entities/profile.dart';
import 'package:pocket_wallet/features/profile/domain/repos/profile_repository.dart';

class LocalProfileRepository implements ProfileRepository {
  const LocalProfileRepository(this._auth, this._storage);

  static const defaultName = 'Anas';

  final AuthLocalDataSource _auth;
  final FlutterSecureStorage _storage;

  @override
  Future<ApiResult<Profile>> getProfile() async {
    try {
      final phone = await _auth.sessionPhone();
      if (phone == null) return const ApiFailure(UnknownFailure());
      final name = await _storage.read(key: _nameKey(phone));
      return ApiSuccess(Profile(name: name ?? defaultName, phone: phone));
    } on Exception {
      return const ApiFailure(UnknownFailure());
    }
  }

  @override
  Future<ApiResult<Profile>> saveName(String name) async {
    try {
      final phone = await _auth.sessionPhone();
      if (phone == null || name.isEmpty) {
        return const ApiFailure(UnknownFailure());
      }
      await _storage.write(key: _nameKey(phone), value: name);
      return ApiSuccess(Profile(name: name, phone: phone));
    } on Exception {
      return const ApiFailure(UnknownFailure());
    }
  }

  String _nameKey(String phone) => 'name_$phone';
}
