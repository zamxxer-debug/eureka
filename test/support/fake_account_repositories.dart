import 'dart:async';

import 'package:eureka/features/auth/domain/auth_failure.dart';
import 'package:eureka/features/auth/domain/auth_repository.dart';
import 'package:eureka/features/auth/domain/auth_user.dart';
import 'package:eureka/features/onboarding/domain/onboarding_answers.dart';
import 'package:eureka/features/onboarding/domain/user_profile.dart';
import 'package:eureka/features/onboarding/domain/user_profile_repository.dart';

class FakeAuthRepository implements AuthRepository {
  final _changes = StreamController<AuthUser?>.broadcast(sync: true);
  final _accounts = <String, ({String password, AuthUser user})>{};
  final resetRequests = <String>[];
  AuthUser? _currentUser;

  @override
  Stream<AuthUser?> get userChanges async* {
    yield _currentUser;
    yield* _changes.stream;
  }

  @override
  Future<void> createAccount({
    required String email,
    required String password,
  }) async {
    if (_accounts.containsKey(email)) {
      throw const AuthFailure(AuthFailureReason.emailAlreadyInUse);
    }
    final user = AuthUser(
      id: 'test-user-${_accounts.length + 1}',
      email: email,
    );
    _accounts[email] = (password: password, user: user);
    _setCurrentUser(user);
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final account = _accounts[email];
    if (account == null || account.password != password) {
      throw const AuthFailure(AuthFailureReason.invalidCredentials);
    }
    _setCurrentUser(account.user);
  }

  @override
  Future<void> sendPasswordResetEmail({required String email}) async {
    resetRequests.add(email);
  }

  @override
  Future<void> signOut() async => _setCurrentUser(null);

  @override
  Future<void> deleteAccount() async => _setCurrentUser(null);

  void _setCurrentUser(AuthUser? user) {
    _currentUser = user;
    _changes.add(user);
  }

  Future<void> dispose() => _changes.close();
}

class FakeUserProfileRepository implements UserProfileRepository {
  final _profiles = <String, UserProfile>{};
  final _changes = <String, StreamController<UserProfile?>>{};

  @override
  Stream<UserProfile?> watchProfile(String uid) async* {
    yield _profiles[uid];
    yield* _controllerFor(uid).stream;
  }

  @override
  Future<void> saveOnboarding({
    required AuthUser user,
    required OnboardingAnswers answers,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final profile = UserProfile(
      uid: user.id,
      email: user.email,
      onboardingCompleted: true,
      onboardingAnswers: answers,
      createdAtEpochMillis: now,
      updatedAtEpochMillis: now,
    );
    _profiles[user.id] = profile;
    _controllerFor(user.id).add(profile);
  }

  StreamController<UserProfile?> _controllerFor(String uid) {
    return _changes.putIfAbsent(
      uid,
      () => StreamController<UserProfile?>.broadcast(sync: true),
    );
  }

  Future<void> dispose() async {
    for (final controller in _changes.values) {
      await controller.close();
    }
  }
}
