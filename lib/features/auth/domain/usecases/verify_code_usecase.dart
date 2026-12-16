import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/verify_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/repos/auth_repository.dart';

class VerifyCodeUseCase {
  const VerifyCodeUseCase(this._repository);

  final AuthRepository _repository;

  Future<ApiResult<VerifyCodeResult>> call({
    required String phone,
    required String code,
  }) => _repository.verifyCode(phone: phone, code: code);
}
