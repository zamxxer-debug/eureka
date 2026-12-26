import 'onboarding_answers.dart';

class PersonalizedPlan {
  const PersonalizedPlan({
    required this.name,
    required this.description,
    required this.sessions,
  });

  final String name;
  final String description;
  final List<String> sessions;

  factory PersonalizedPlan.fromAnswers(OnboardingAnswers answers) {
    final plan = switch (answers.goal) {
      FitnessGoal.strength => (
        name: 'Strength foundations',
        description:
            'A steady, progressive plan built around getting stronger.',
      ),
      FitnessGoal.muscle => (
        name: 'Muscle & momentum',
        description: 'A balanced routine that builds consistency and capacity.',
      ),
      FitnessGoal.generalFitness => (
        name: 'Everyday fitness',
        description: 'A flexible routine for sustainable, all-round fitness.',
      ),
    };

    return PersonalizedPlan(
      name: plan.name,
      description: plan.description,
      sessions: _weeklySessions(answers.trainingDaysPerWeek),
    );
  }

  static List<String> _weeklySessions(int trainingDays) {
    return switch (trainingDays) {
      2 => const ['Full body A', 'Full body B'],
      3 => const ['Full body A', 'Full body B', 'Full body C'],
      4 => const [
        'Upper body A',
        'Lower body A',
        'Upper body B',
        'Lower body B',
      ],
      5 => const ['Push', 'Pull', 'Legs', 'Upper body', 'Lower body'],
      _ => const ['Push A', 'Pull A', 'Legs A', 'Push B', 'Pull B', 'Legs B'],
    };
  }
}
