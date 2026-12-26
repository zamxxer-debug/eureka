// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_answers.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OnboardingAnswers _$OnboardingAnswersFromJson(Map<String, dynamic> json) =>
    _OnboardingAnswers(
      goal: $enumDecode(_$FitnessGoalEnumMap, json['goal']),
      experience: $enumDecode(_$ExperienceLevelEnumMap, json['experience']),
      trainingDaysPerWeek: (json['trainingDaysPerWeek'] as num).toInt(),
      equipment: $enumDecode(_$EquipmentAccessEnumMap, json['equipment']),
    );

Map<String, dynamic> _$OnboardingAnswersToJson(_OnboardingAnswers instance) =>
    <String, dynamic>{
      'goal': _$FitnessGoalEnumMap[instance.goal]!,
      'experience': _$ExperienceLevelEnumMap[instance.experience]!,
      'trainingDaysPerWeek': instance.trainingDaysPerWeek,
      'equipment': _$EquipmentAccessEnumMap[instance.equipment]!,
    };

const _$FitnessGoalEnumMap = {
  FitnessGoal.strength: 'strength',
  FitnessGoal.muscle: 'muscle',
  FitnessGoal.generalFitness: 'generalFitness',
};

const _$ExperienceLevelEnumMap = {
  ExperienceLevel.beginner: 'beginner',
  ExperienceLevel.intermediate: 'intermediate',
  ExperienceLevel.advanced: 'advanced',
};

const _$EquipmentAccessEnumMap = {
  EquipmentAccess.fullGym: 'fullGym',
  EquipmentAccess.homeEquipment: 'homeEquipment',
  EquipmentAccess.bodyweightOnly: 'bodyweightOnly',
};
