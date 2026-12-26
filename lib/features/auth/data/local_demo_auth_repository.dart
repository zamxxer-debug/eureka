import 'dart:async';
import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../domain/auth_failure.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

class LocalDemoAuthRepository implements AuthRepository {
  static const _emailKey = 'eureka.demo.email';
  static const _uidKey = 'eureka.demo.uid';
  static const _saltKey = 'eureka.demo.passwordSalt';
  static const _passwordHashKey = 'eureka.demo.passwordHash';
  final _changes = StreamController<AuthUser?>.broadcast(sync: true);
  AuthUser? _currentUser;

  @override
  Stream<AuthUser?> get userChanges async* {
    yield _currentUser ?? await _loadCurrentUser();
    yield* _changes.stream;
  }

  Future<AuthUser?> _loadCurrentUser() async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool('eureka.demo.signedIn') != true) return null;
    final email = preferences.getString(_emailKey);
    final uid = preferences.getString(_uidKey);
    if (email == null || uid == null) return null;
    return _currentUser = AuthUser(id: uid, email: email);
  }

  @override
  Future<void> createAccount({
    required String email,
    required String password,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getString(_emailKey) != null) {
      throw const AuthFailure(AuthFailureReason.emailAlreadyInUse);
    }
    final normalizedEmail = email.trim().toLowerCase();
    final salt = const Uuid().v4();
    await preferences.setString(_emailKey, normalizedEmail);
    await preferences.setString(_uidKey, const Uuid().v4());
    await preferences.setString(_saltKey, salt);
    await preferences.setString(
      _passwordHashKey,
      _hashPassword(salt, password),
    );
    await _setSignedIn(preferences, normalizedEmail);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final preferences = await SharedPreferences.getInstance();
    final storedEmail = preferences.getString(_emailKey);
    final salt = preferences.getString(_saltKey);
    final storedHash = preferences.getString(_passwordHashKey);
    final normalizedEmail = email.trim().toLowerCase();
    if (storedEmail != normalizedEmail ||
        salt == null ||
        storedHash == null ||
        _hashPassword(salt, password) != storedHash) {
      throw const AuthFailure(AuthFailureReason.invalidCredentials);
    }
    await _setSignedIn(preferences, normalizedEmail);
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    throw const AuthFailure(AuthFailureReason.unknown);
  }

  @override
  Future<void> signOut() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('eureka.demo.signedIn', false);
    _currentUser = null;
    _changes.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    final preferences = await SharedPreferences.getInstance();
    for (final key in preferences.getKeys().where(
      (key) => key.startsWith('eureka.'),
    )) {
      await preferences.remove(key);
    }
    _currentUser = null;
    _changes.add(null);
  }

  Future<void> _setSignedIn(SharedPreferences preferences, String email) async {
    final uid = preferences.getString(_uidKey);
    if (uid == null) throw const AuthFailure(AuthFailureReason.unknown);
    await preferences.setBool('eureka.demo.signedIn', true);
    _currentUser = AuthUser(id: uid, email: email);
    _changes.add(_currentUser);
  }

  String _hashPassword(String salt, String password) {
    return sha256.convert(utf8.encode('$salt:$password')).toString();
  }
}
