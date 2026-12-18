import 'package:bloc/bloc.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/auth_status.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/logout_usecase.dart';

class AuthCubit extends Cubit<AuthStatus> {
  AuthCubit(this._checkSession, this._logout)
    : super(AuthStatus.unauthenticated);

  final CheckSessionUseCase _checkSession;
  final LogoutUseCase _logout;

  Future<void> checkSession() async {
    final result = await _checkSession();
    if (result case ApiSuccess(data: true)) emit(AuthStatus.authenticated);
  }

  void codeVerified({required bool hasPin}) =>
      emit(hasPin ? AuthStatus.authenticated : AuthStatus.pinRequired);

  void pinSaved() => emit(AuthStatus.authenticated);

  Future<void> logout() async {
    await _logout();
    emit(AuthStatus.unauthenticated);
  }
}
