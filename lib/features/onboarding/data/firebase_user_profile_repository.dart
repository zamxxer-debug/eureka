import 'package:cloud_firestore/cloud_firestore.dart';

import '../../auth/domain/auth_user.dart';
import '../domain/onboarding_answers.dart';
import '../domain/user_profile.dart';
import '../domain/user_profile_repository.dart';

class FirebaseUserProfileRepository implements UserProfileRepository {
  FirebaseUserProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  @override
  Stream<UserProfile?> watchProfile(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (data == null) return null;
      final profile = UserProfile.fromJson(data);
      if (profile.uid != uid) {
        throw StateError('The profile document does not match its owner.');
      }
      return profile;
    });
  }

  @override
  Future<void> saveOnboarding({
    required AuthUser user,
    required OnboardingAnswers answers,
  }) async {
    final reference = _firestore.collection('users').doc(user.id);
    final now = DateTime.now().millisecondsSinceEpoch;

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      final existingCreatedAt = snapshot.data()?['createdAtEpochMillis'];
      if (snapshot.exists && existingCreatedAt is! int) {
        throw StateError('The existing profile has an invalid creation time.');
      }

      final profile = UserProfile(
        uid: user.id,
        email: user.email,
        onboardingCompleted: true,
        onboardingAnswers: answers,
        createdAtEpochMillis: existingCreatedAt is int
            ? existingCreatedAt
            : now,
        updatedAtEpochMillis: now,
      );
      transaction.set(reference, profile.toJson());
    });
  }
}
