import 'package:event_pass/modules/auth/model/user_model.dart';
import 'package:event_pass/shared/networks/network_failure.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthSuccess extends AuthState {
  const AuthSuccess(this.user);

  final UserModel user;
}

class AuthError extends AuthState {
  const AuthError(this.failure);

  final NetworkFailure failure;
}
