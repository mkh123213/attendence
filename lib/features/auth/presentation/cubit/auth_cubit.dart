import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repos/auth_repo.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepo _repo;
  StreamSubscription<User?>? _authSub;

  AuthCubit(this._repo) : super(const AuthState()) {
    _authSub = _repo.authStateChanges.listen((user) async {
      if (state.isLoading) return;
      if (user != null) {
        final role = await _repo.getUserRole(user.uid);
        emit(state.copyWith(user: user, role: role));
      } else {
        emit(state.copyWith(clearUser: true));
      }
    });
  }

  Future<void> loadInitialState() async {
    final user = _repo.currentUser;
    if (user != null) {
      final role = await _repo.getUserRole(user.uid);
      emit(state.copyWith(user: user, role: role));
    }
  }

  Future<void> signIn(String email, String password) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final cred = await _repo.signIn(email, password);
      final role = await _repo.getUserRole(cred.user!.uid);
      emit(state.copyWith(user: cred.user, role: role, isLoading: false));
    } on FirebaseAuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: _mapError(e.code)));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'error_unknown'));
    }
  }

  Future<void> register(String email, String password) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final cred = await _repo.register(email, password);
      await _repo.setUserRole(cred.user!.uid, 'guard', email);
      emit(state.copyWith(user: cred.user, role: 'guard', isLoading: false));
    } on FirebaseAuthException catch (e) {
      emit(state.copyWith(isLoading: false, error: _mapError(e.code)));
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'error_unknown'));
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _repo.sendPasswordResetEmail(email);
      emit(state.copyWith(passwordResetSent: true));
    } on FirebaseAuthException catch (e) {
      emit(state.copyWith(error: _mapError(e.code)));
    } catch (_) {
      emit(state.copyWith(error: 'error_unknown'));
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    emit(const AuthState());
  }

  String _mapError(String code) {
    switch (code) {
      case 'user-not-found':
        return 'error_user_not_found';
      case 'wrong-password':
        return 'error_wrong_password';
      case 'invalid-email':
        return 'error_invalid_email';
      case 'email-already-in-use':
        return 'error_email_in_use';
      case 'weak-password':
        return 'error_weak_password';
      case 'invalid-credential':
        return 'error_invalid_credentials';
      default:
        return 'error_unknown';
    }
  }

  @override
  Future<void> close() {
    _authSub?.cancel();
    return super.close();
  }
}
