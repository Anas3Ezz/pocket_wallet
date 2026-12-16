import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/send_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';

class SendCodeUseCase {
  const SendCodeUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<SendCodeResult>> call(String phone) =>
      _repository.sendCode(phone);
}
