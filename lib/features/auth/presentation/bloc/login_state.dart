part of 'login_cubit.dart';

sealed class LoginState {
  const LoginState();
}

final class LoginIdle extends LoginState {
  const LoginIdle();
}

final class LoginInvalidPhone extends LoginState {
  const LoginInvalidPhone();
}

final class LoginSending extends LoginState {
  const LoginSending();
}

final class LoginCodeSent extends LoginState {
  const LoginCodeSent(this.phone);

  final String phone;
}

final class LoginLockedOut extends LoginState {
  const LoginLockedOut();
}

final class LoginError extends LoginState {
  const LoginError(this.failure);

  final Failure failure;
}
