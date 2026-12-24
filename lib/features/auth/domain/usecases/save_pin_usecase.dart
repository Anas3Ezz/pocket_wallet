import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';

class SavePinUseCase {
  const SavePinUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<void>> call(String pin) => _repository.savePin(pin);
}
