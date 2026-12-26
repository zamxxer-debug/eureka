import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../auth/domain/auth_user.dart';
import '../domain/onboarding_answers.dart';
import '../domain/user_profile.dart';
import '../domain/user_profile_repository.dart';

class LocalDemoUserProfileRepository implements UserProfileRepository {
  final _changes = <String, StreamController<UserProfile?>>{};

  @override
  Stream<UserProfile?> watchProfile(String uid) async* {
    yield await _read(uid);
    yield* _controllerFor(uid).stream;
  }

  @override
  Future<void> saveOnboarding({
    required AuthUser user,
    required OnboardingAnswers answers,
  }) async {
    final existing = await _read(user.id);
    final now = DateTime.now().millisecondsSinceEpoch;
    final profile = UserProfile(
      uid: user.id,
      email: user.email,
      onboardingCompleted: true,
      onboardingAnswers: answers,
      createdAtEpochMillis: existing?.createdAtEpochMillis ?? now,
      updatedAtEpochMillis: now,
    );
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_key(user.id), jsonEncode(profile.toJson()));
    _controllerFor(user.id).add(profile);
  }

  Future<UserProfile?> _read(String uid) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key(uid));
    if (raw == null) return null;
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  StreamController<UserProfile?> _controllerFor(String uid) {
    return _changes.putIfAbsent(
      uid,
      () => StreamController<UserProfile?>.broadcast(sync: true),
    );
  }

  String _key(String uid) => 'eureka.demo.profile.$uid';
}
