import 'package:freezed_annotation/freezed_annotation.dart';

import 'onboarding_answers.dart';

part 'user_profile.freezed.dart';
part 'user_profile.g.dart';

@freezed
abstract class UserProfile with _$UserProfile {
  const factory UserProfile({
    required String uid,
    required String email,
    required bool onboardingCompleted,
    OnboardingAnswers? onboardingAnswers,
    required int createdAtEpochMillis,
    required int updatedAtEpochMillis,
  }) = _UserProfile;

  factory UserProfile.fromJson(Map<String, dynamic> json) =>
      _$UserProfileFromJson(json);
}
