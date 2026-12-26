import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_session.dart';
import '../../features/auth/data/firebase_auth_repository.dart';
import '../../features/auth/domain/auth_repository.dart';
import '../../features/onboarding/data/firebase_user_profile_repository.dart';
import '../../features/onboarding/domain/user_profile_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FirebaseAuthRepository(FirebaseAuth.instance),
);

final userProfileRepositoryProvider = Provider<UserProfileRepository>(
  (ref) => FirebaseUserProfileRepository(FirebaseFirestore.instance),
);

final appSessionProvider = StreamProvider.autoDispose<AppSession>((ref) {
  final authRepository = ref.watch(authRepositoryProvider);
  final profileRepository = ref.watch(userProfileRepositoryProvider);

  return authRepository.userChanges.asyncExpand((user) {
    if (user == null) return Stream.value(const AppSession.signedOut());

    return profileRepository.watchProfile(user.id).map((profile) {
      if (profile == null ||
          !profile.onboardingCompleted ||
          profile.onboardingAnswers == null) {
        return AppSession.onboardingRequired(user: user, profile: profile);
      }
      return AppSession.ready(user: user, profile: profile);
    });
  });
});
