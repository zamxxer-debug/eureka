import 'package:freezed_annotation/freezed_annotation.dart';

part 'onboarding_answers.freezed.dart';
part 'onboarding_answers.g.dart';

enum FitnessGoal { strength, muscle, generalFitness }

enum ExperienceLevel { beginner, intermediate, advanced }

enum EquipmentAccess { fullGym, homeEquipment, bodyweightOnly }

@freezed
abstract class OnboardingAnswers with _$OnboardingAnswers {
  const factory OnboardingAnswers({
    required FitnessGoal goal,
    required ExperienceLevel experience,
    required int trainingDaysPerWeek,
    required EquipmentAccess equipment,
  }) = _OnboardingAnswers;

  factory OnboardingAnswers.fromJson(Map<String, dynamic> json) =>
      _$OnboardingAnswersFromJson(json);
}

extension FitnessGoalLabel on FitnessGoal {
  String get label => switch (this) {
    FitnessGoal.strength => 'Build strength',
    FitnessGoal.muscle => 'Build muscle',
    FitnessGoal.generalFitness => 'Improve general fitness',
  };
}

extension ExperienceLevelLabel on ExperienceLevel {
  String get label => switch (this) {
    ExperienceLevel.beginner => 'New to training',
    ExperienceLevel.intermediate => 'Some experience',
    ExperienceLevel.advanced => 'Experienced',
  };
}

extension EquipmentAccessLabel on EquipmentAccess {
  String get label => switch (this) {
    EquipmentAccess.fullGym => 'Full gym',
    EquipmentAccess.homeEquipment => 'Home equipment',
    EquipmentAccess.bodyweightOnly => 'Bodyweight only',
  };
}
