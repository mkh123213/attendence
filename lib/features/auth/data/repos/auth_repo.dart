import 'package:firebase_auth/firebase_auth.dart';
import '../data_source/auth_firebase_data_source.dart';

class AuthRepo {
  final AuthFirebaseDataSource _dataSource;

  AuthRepo(this._dataSource);

  User? get currentUser => _dataSource.currentUser;

  Stream<User?> get authStateChanges => _dataSource.authStateChanges;

  Future<UserCredential> signIn(String email, String password) =>
      _dataSource.signInWithEmail(email, password);

  Future<UserCredential> register(String email, String password) =>
      _dataSource.registerWithEmail(email, password);

  Future<void> signOut() => _dataSource.signOut();

  Future<void> sendPasswordResetEmail(String email) =>
      _dataSource.sendPasswordResetEmail(email);

  Future<String> getUserRole(String uid) => _dataSource.getUserRole(uid);

  Future<void> setUserRole(String uid, String role, String email) =>
      _dataSource.setUserRole(uid, role, email);
}
