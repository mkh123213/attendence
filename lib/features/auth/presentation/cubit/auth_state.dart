import 'package:firebase_auth/firebase_auth.dart';

class AuthState {
  final User? user;
  final String role;
  final bool isLoading;
  final String? error;
  final bool passwordResetSent;

  const AuthState({
    this.user,
    this.role = 'guard',
    this.isLoading = false,
    this.error,
    this.passwordResetSent = false,
  });

  bool get isLoggedIn => user != null;
  bool get isAdmin => role == 'admin';

  String get displayName =>
      user?.displayName ?? user?.email?.split('@').first ?? '';

  AuthState copyWith({
    User? user,
    String? role,
    bool? isLoading,
    String? error,
    bool? passwordResetSent,
    bool clearUser = false,
    bool clearError = false,
  }) =>
      AuthState(
        user: clearUser ? null : (user ?? this.user),
        role: clearUser ? 'guard' : (role ?? this.role),
        isLoading: isLoading ?? this.isLoading,
        error: clearError ? null : (error ?? this.error),
        passwordResetSent: passwordResetSent ?? this.passwordResetSent,
      );
}
