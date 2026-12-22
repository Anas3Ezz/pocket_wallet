import 'package:bloc/bloc.dart';
import 'package:pocket_wallet/core/error/failure.dart';
import 'package:pocket_wallet/core/network/api_result.dart';
import 'package:pocket_wallet/features/auth/domain/entities/auth_status.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/check_session_usecase.dart';
import 'package:pocket_wallet/features/auth/domain/usecases/logout_usecase.dart';

part 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._checkSession, this._logout) : super(const AuthState());

  final CheckSessionUseCase _checkSession;
  final LogoutUseCase _logout;

  Future<void> checkSession() async {
    final result = await _checkSession();
    if (result case ApiSuccess(data: true)) {
      emit(const AuthState(status: AuthStatus.authenticated));
    }
  }

  void codeVerified({required bool hasPin}) => emit(
    AuthState(
      status: hasPin ? AuthStatus.authenticated : AuthStatus.pinRequired,
    ),
  );

  void pinSaved() => emit(const AuthState(status: AuthStatus.authenticated));

  Future<void> logout() async {
    final result = await _logout();
    emit(switch (result) {
      ApiSuccess() => const AuthState(),
      ApiFailure(:final failure) => AuthState(
        status: state.status,
        failure: failure,
      ),
    });
  }
}
