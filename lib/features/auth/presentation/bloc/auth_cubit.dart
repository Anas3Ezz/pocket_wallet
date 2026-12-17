import 'package:bloc/bloc.dart';
import 'package:pocket_wallet/features/auth/domain/entities/auth_status.dart';

class AuthCubit extends Cubit<AuthStatus> {
  AuthCubit() : super(AuthStatus.unauthenticated);

  void codeVerified({required bool hasPin}) =>
      emit(hasPin ? AuthStatus.authenticated : AuthStatus.pinRequired);

  void pinSaved() => emit(AuthStatus.authenticated);

  void logout() => emit(AuthStatus.unauthenticated);
}
