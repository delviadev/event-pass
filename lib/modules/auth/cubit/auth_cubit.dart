import 'package:event_pass/modules/auth/repository/auth_repository.dart';
import 'package:event_pass/shared/networks/network_failure.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({AuthRepository? repository})
    : _repository = repository ?? AuthRepository(),
      super(const AuthInitial());

  final AuthRepository _repository;

  Future<void> login({required String email, required String password}) async {
    if (email.trim().isEmpty || password.isEmpty) {
      emit(const AuthError(NetworkFailure('Email dan password wajib diisi.')));
      return;
    }

    emit(const AuthLoading());

    try {
      final user = await _repository.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      emit(AuthSuccess(user));
    } catch (e) {
      emit(AuthError(NetworkFailure.fromException(e)));
    }
  }

  Future<void> logout() async {
    await _repository.signOut();
    emit(const AuthInitial());
  }

  Future<void> checkAuthStatus() async {
    emit(const AuthLoading());

    final firebaseUser = _repository.currentUser;

    if (firebaseUser == null) {
      emit(const AuthUnauthenticated());
      return;
    }

    try {
      final user = await _repository.getUserProfile(firebaseUser.uid);
      if (user == null) {
        emit(const AuthUnauthenticated());
        return;
      }
      emit(AuthSuccess(user));
    } catch (e) {
      emit(const AuthUnauthenticated());
    }
  }
}
