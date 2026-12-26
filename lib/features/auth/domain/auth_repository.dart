import 'auth_user.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> get userChanges;

  Future<void> createAccount({required String email, required String password});

  Future<void> signIn({required String email, required String password});

  Future<void> sendPasswordResetEmail({required String email});

  Future<void> signOut();

  Future<void> deleteAccount();
}
