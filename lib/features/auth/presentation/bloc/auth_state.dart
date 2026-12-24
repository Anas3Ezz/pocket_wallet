part of 'auth_cubit.dart';

final class AuthState {
  const AuthState({this.status = AuthStatus.unauthenticated, this.failure});

  final AuthStatus status;
  final Failure? failure;
}
