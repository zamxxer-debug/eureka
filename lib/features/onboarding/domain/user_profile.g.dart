// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_UserProfile _$UserProfileFromJson(Map<String, dynamic> json) => _UserProfile(
  uid: json['uid'] as String,
  email: json['email'] as String,
  onboardingCompleted: json['onboardingCompleted'] as bool,
  onboardingAnswers: json['onboardingAnswers'] == null
      ? null
      : OnboardingAnswers.fromJson(
          json['onboardingAnswers'] as Map<String, dynamic>,
        ),
  createdAtEpochMillis: (json['createdAtEpochMillis'] as num).toInt(),
  updatedAtEpochMillis: (json['updatedAtEpochMillis'] as num).toInt(),
);

Map<String, dynamic> _$UserProfileToJson(_UserProfile instance) =>
    <String, dynamic>{
      'uid': instance.uid,
      'email': instance.email,
      'onboardingCompleted': instance.onboardingCompleted,
      'onboardingAnswers': instance.onboardingAnswers,
      'createdAtEpochMillis': instance.createdAtEpochMillis,
      'updatedAtEpochMillis': instance.updatedAtEpochMillis,
    };
