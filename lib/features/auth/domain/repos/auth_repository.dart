import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/send_code_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/verify_code_result.dart';

abstract interface class AuthRepository {
  Future<ApiResult<SendCodeResult>> sendCode(String phone);

  Future<ApiResult<VerifyCodeResult>> verifyCode({
    required String phone,
    required String code,
  });

  Future<ApiResult<void>> savePin(String pin);

  Future<ApiResult<bool>> hasSession();

  Future<ApiResult<void>> logout();
}
