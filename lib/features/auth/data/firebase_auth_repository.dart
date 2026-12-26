import 'package:firebase_auth/firebase_auth.dart' as firebase;

import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth);

  final firebase.FirebaseAuth _auth;

  @override
  Stream<AuthUser?> get userChanges => _auth.authStateChanges().map((user) {
    if (user == null) return null;
    final email = user.email;
    if (email == null) {
      throw const AuthFailure(AuthFailureReason.unknown);
    }
    return AuthUser(id: user.uid, email: email);
  });

  @override
  Future<void> createAccount({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on firebase.FirebaseAuthException catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
    } on firebase.FirebaseAuthException catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } on firebase.FirebaseAuthException catch (error) {
      throw _mapFailure(error);
    }
  }

  @override
  Future<void> signOut() => _auth.signOut();

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) return;
    try {
      await user.delete();
    } on firebase.FirebaseAuthException catch (error) {
      throw _mapFailure(error);
    }
  }

  AuthFailure _mapFailure(firebase.FirebaseAuthException error) {
    final reason = switch (error.code) {
      'invalid-credential' ||
      'user-not-found' ||
      'wrong-password' => AuthFailureReason.invalidCredentials,
      'email-already-in-use' => AuthFailureReason.emailAlreadyInUse,
      'invalid-email' => AuthFailureReason.invalidEmail,
      'weak-password' => AuthFailureReason.weakPassword,
      'too-many-requests' => AuthFailureReason.tooManyRequests,
      'user-disabled' => AuthFailureReason.accountDisabled,
      'network-request-failed' => AuthFailureReason.network,
      _ => AuthFailureReason.unknown,
    };
    return AuthFailure(reason);
  }
}
